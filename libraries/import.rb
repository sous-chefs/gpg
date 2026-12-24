module Gpg
  class Import
    attr_reader :fingerprint

    def initialize(resource)
      @resource = resource
      file = resource.key_file
      server = resource.keyserver
      unless [file, server].compact.size == 1 && !(file || server).strip.empty?
        raise ArgumentError, 'Provide exactly one of key_file and keyserver'
      end

      @fingerprint = resource.key_fingerprint&.upcase
      if (server || @fingerprint) && !@fingerprint.to_s.match?(/\A(?:[A-F0-9]{40}|[A-F0-9]{64})\z/)
        raise ArgumentError, 'Provide a full primary key fingerprint'
      end
      if resource.override_default_keyring && !resource.pubring_file.to_s.start_with?('/')
        raise ArgumentError, 'Provide an absolute pubring_file'
      end
    end

    def inspect_file
      # Import the same bytes that were inspected, even if the file is replaced.
      @content = command('cat', '--', @resource.key_file).stdout
      listing = gpg('--with-colons', '--show-keys', input: @content)
      keys = primary_keys(listing)
      raise ArgumentError, 'Expected one public primary key' unless keys.one? && !listing.match?(/^sec:/)
      raise ArgumentError, 'Primary fingerprint mismatch' if @fingerprint && @fingerprint != keys.first

      @fingerprint = keys.first
    end

    def installed?
      primary_keys(gpg('--with-colons', '--list-keys')).include?(@fingerprint)
    end

    def install
      if @resource.keyserver
        gpg('--keyserver', @resource.keyserver, '--recv-keys', @fingerprint)
      else
        gpg('--import', input: @content)
      end
      raise "GnuPG did not import #{@fingerprint} into the selected keyring" unless installed?
    end

    private

    def primary_keys(listing)
      primary = false
      keys = []
      listing.each_line do |line|
        fields = line.split(':')
        case fields.first
        when 'pub'
          primary = true
        when 'sub', 'sec', 'ssb'
          primary = false
        when 'fpr'
          keys << fields.fetch(9) if primary
          primary = false
        end
      end
      keys
    end

    def gpg(*args, input: nil)
      options = ['gpg2', '--batch', '--no-options', '--homedir', @resource.home_dir]
      if @resource.override_default_keyring
        config = ::File.join(@resource.home_dir, 'common.conf')
        if ::File.file?(config) && ::File.foreach(config).any? { |line| line.match?(/^\s*use-keyboxd\b/) }
          raise ArgumentError, 'Use a GnuPG home without keyboxd for a custom pubring_file'
        end
        options.push('--no-default-keyring', '--keyring', @resource.pubring_file)
      end
      command(*options, *args, input: input).stdout
    end

    def command(*args, input: nil)
      result = Mixlib::ShellOut.new(*args, input: input, user: @resource.user, group: @resource.group)
      result.run_command
      result.error!
      result
    end
  end
end
