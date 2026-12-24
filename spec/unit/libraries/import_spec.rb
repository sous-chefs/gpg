require 'spec_helper'
require_relative '../../../libraries/import'

describe Gpg::Import do
  let(:fingerprint) { 'A' * 40 }
  let(:primary) { "pub::::::::::\nfpr:::::::::#{fingerprint}:\n" }
  let(:source) { { key_file: '/tmp/source.gpg', keyserver: nil, key_fingerprint: nil, override_default_keyring: false, home_dir: '/tmp/keys' } }
  let(:resource) { double(source) }
  let(:importer) { described_class.new(resource) }

  def inspect_source(records)
    allow(importer).to receive(:command).with('cat', '--', source[:key_file]).and_return(double(stdout: 'snapshot'))
    allow(importer).to receive(:gpg).with('--with-colons', '--show-keys', input: 'snapshot').and_return(records)
    importer.inspect_file
  end

  it 'requires one source' do
    expect { described_class.new(double(source.merge(key_file: nil))) }.to raise_error(ArgumentError, /exactly one/)
    expect { described_class.new(double(source.merge(keyserver: 'server'))) }.to raise_error(ArgumentError, /exactly one/)
  end

  it 'requires a full remote fingerprint' do
    expect { described_class.new(double(source.merge(keyserver: 'server', key_file: nil, key_fingerprint: '12345678'))) }.to raise_error(ArgumentError, /full primary/)
  end

  it 'inspects the same bytes used by the import and skips subkey fingerprints' do
    inspect_source(primary + "sub::::::::::\nfpr:::::::::#{'B' * 40}:\n")
    expect(importer.fingerprint).to eq(fingerprint)
    expect(importer).to receive(:gpg).with('--import', input: 'snapshot')
    expect(importer).to receive(:gpg).with('--with-colons', '--list-keys').and_return(primary)
    importer.install
  end

  it 'rejects multiple primary keys' do
    expect { inspect_source(primary * 2) }.to raise_error(ArgumentError, /one public/)
  end

  it 'rejects an unexpected primary fingerprint' do
    source[:key_fingerprint] = 'B' * 40
    expect { inspect_source(primary) }.to raise_error(ArgumentError, /mismatch/)
  end

  it 'fails when the keyserver does not supply the requested primary key' do
    source.merge!(key_file: nil, keyserver: 'server', key_fingerprint: fingerprint.downcase)
    expect(importer).to receive(:gpg).with('--keyserver', 'server', '--recv-keys', fingerprint)
    expect(importer).to receive(:gpg).with('--with-colons', '--list-keys').and_return('')
    expect { importer.install }.to raise_error(/did not import/)
  end
end
