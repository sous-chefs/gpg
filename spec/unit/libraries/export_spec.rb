require 'spec_helper'
require_relative '../../../libraries/export'

describe Gpg::Export do
  let(:fingerprint) { 'A' * 40 }
  let(:listing) { "pub::::::::::\nfpr:::::::::#{fingerprint}:\nsub::::::::::\nfpr:::::::::#{'B' * 40}:\n" }
  let(:resource) { double(name_real: 'release', armor: true, key_fingerprint: nil) }
  let(:exporter) { described_class.new(resource) }

  it 'exports a unique name by its primary fingerprint and checks the result' do
    expect(exporter).to receive(:gpg).with('--with-colons', '--list-keys', '--', 'release').and_return(listing)
    expect(exporter).to receive(:gpg).with('--armor', '--export', '--', fingerprint).and_return('armored')
    expect(exporter).to receive(:gpg).with('--with-colons', '--show-keys', input: 'armored').and_return(listing)
    expect(exporter.content).to eq('armored')
  end

  it 'keeps binary exports intact' do
    allow(resource).to receive(:key_fingerprint).and_return(fingerprint.downcase)
    allow(resource).to receive(:armor).and_return(false)
    data = "\xFF\x00".b
    expect(exporter).to receive(:gpg).with('--with-colons', '--list-keys', '--', fingerprint).and_return(listing)
    expect(exporter).to receive(:gpg).with('--export', '--', fingerprint).and_return(data)
    expect(exporter).to receive(:gpg).with('--with-colons', '--show-keys', input: data).and_return(listing)
    expect(exporter.content).to eq(data)
  end

  it 'rejects ambiguous names' do
    expect(exporter).to receive(:gpg).once.and_return(listing * 2)
    expect { exporter.content }.to raise_error(ArgumentError, /exactly one/)
  end

  it 'rejects short fingerprints' do
    allow(resource).to receive(:key_fingerprint).and_return('12345678')
    expect { exporter.content }.to raise_error(ArgumentError, /full primary/)
  end

  it 'rejects empty exports' do
    allow(exporter).to receive(:gpg).and_return(listing, '')
    expect { exporter.content }.to raise_error(/empty export/)
  end

  it 'rejects mismatched exports' do
    allow(exporter).to receive(:gpg).and_return(listing, 'encoded', listing.sub(fingerprint, 'C' * 40))
    expect { exporter.content }.to raise_error(/differs/)
  end
end
