require 'tmpdir'

module Gpg
  class Verification
    FINGERPRINT = /\A(?:[A-F0-9]{40}|[A-F0-9]{64})\z/.freeze
    FAILURES = %w(BADSIG ERRSIG EXPSIG EXPKEYSIG REVKEYSIG KEYEXPIRED SIGEXPIRED NO_PUBKEY NODATA FAILURE ERROR BADARMOR).freeze

    def initialize(allowed, minimum)
      @allowed = allowed.map { |id| id.to_s.upcase }.uniq
      @minimum = minimum
      raise ArgumentError, 'Use full primary fingerprints' unless @allowed.all? { |id| id.match?(FINGERPRINT) }
      raise ArgumentError, 'Invalid minimum_signers' if minimum < 1 || (!@allowed.empty? && minimum > @allowed.size)
    end

    def verify(path, signature, keyring)
      [path, signature, keyring].compact.each do |file|
        raise ArgumentError, "Expected a regular file: #{file}" unless ::File.file?(file)
      end

      files = [signature, path].compact.map { |file| ::File.expand_path(file) }
      unless signature
        document = ::File.binread(path)
        unless document.match?(/\A-----BEGIN PGP SIGNED MESSAGE-----\r?\n/) &&
               document.scan(/^-----END PGP SIGNATURE-----\r?$/).size == 1 &&
               document.match?(/^-----END PGP SIGNATURE-----(?:\r?\n)?\z/)
          raise ArgumentError, 'Expected a single clear-signed document'
        end
        files = ['-']
      end

      ::Dir.mktmpdir('gpg-verify') do |home|
        command = Mixlib::ShellOut.new('gpg2', '--batch', '--no-options', '--homedir', home,
                                       '--no-auto-key-retrieve', '--no-default-keyring', '--keyring', ::File.expand_path(keyring),
                                       '--status-fd', '1', '--verify', '--', *files, input: document)
        command.run_command
        command.error!
        check_status(command.stdout)
      end
    end

    def check_status(status)
      signers = []
      status.each_line do |line|
        next unless line.start_with?('[GNUPG:] ')

        _, event, *fields = line.split
        raise "GnuPG verification failed: #{event}" if FAILURES.include?(event)
        next unless event == 'VALIDSIG'

        primary = fields[9]
        raise 'Missing primary signer fingerprint' unless primary&.match?(FINGERPRINT)
        raise 'Unexpected primary signer' unless @allowed.empty? || @allowed.include?(primary)

        signers << primary
      end
      raise "Expected at least #{@minimum} distinct primary signers" if signers.uniq.size < @minimum
    end
  end
end
