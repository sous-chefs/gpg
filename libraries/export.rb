module Gpg
  class Export
    def initialize(resource)
      @resource = resource
    end

    def content
      requested = @resource.key_fingerprint&.upcase
      if requested && !requested.match?(/\A(?:[A-F0-9]{40}|[A-F0-9]{64})\z/)
        raise ArgumentError, 'Use a full primary fingerprint for export'
      end

      selector = requested || @resource.name_real
      raise ArgumentError, 'Provide a key name or fingerprint' if selector.strip.empty?

      listing = gpg('--with-colons', '--list-keys', '--', selector)
      selected = primary_fingerprint(listing)
      raise 'Expected the requested primary fingerprint' if requested && selected != requested

      flags = @resource.armor ? ['--armor'] : []
      data = gpg(*flags, '--export', '--', selected).b
      raise 'GnuPG returned an empty export' if data.empty?

      exported = gpg('--with-colons', '--show-keys', input: data)
      raise 'Exported primary fingerprint differs from selection' unless primary_fingerprint(exported) == selected

      data
    end

    private

    def primary_fingerprint(listing)
      records = listing.lines.select { |line| line.start_with?('pub:', 'sub:', 'fpr:') }
      unless records.one? { |line| line.start_with?('pub:') } && records.first.start_with?('pub:') && records[1]&.start_with?('fpr:')
        raise ArgumentError, 'Expected exactly one public primary key'
      end

      records[1].split(':').fetch(9)
    end

    def gpg(*args, input: nil)
      options = ['gpg2', '--batch', '--no-options', '--homedir', @resource.home_dir]
      if @resource.override_default_keyring
        raise ArgumentError, 'Provide an absolute pubring_file' unless @resource.pubring_file.to_s.start_with?('/')
        config = ::File.join(@resource.home_dir, 'common.conf')
        if ::File.file?(config) && ::File.foreach(config).any? { |line| line.match?(/^\s*use-keyboxd\b/) }
          raise ArgumentError, 'Use a GnuPG home without keyboxd for a custom pubring_file'
        end
        options.push('--no-default-keyring', '--keyring', @resource.pubring_file)
      end

      command = Mixlib::ShellOut.new(*options, *args, user: @resource.user, group: @resource.group, input: input)
      command.run_command
      command.error!
      command.stdout
    end
  end
end
