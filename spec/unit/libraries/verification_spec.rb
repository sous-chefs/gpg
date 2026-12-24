require 'spec_helper'
require_relative '../../../libraries/verification'

describe Gpg::Verification do
  let(:alice) { 'A' * 40 }
  let(:bob) { 'B' * 40 }
  let(:policy) { described_class.new([alice.downcase, bob], 2) }

  def valid(primary, signing = primary)
    "[GNUPG:] VALIDSIG #{signing} 2026-01-01 1767225600 0 4 0 1 8 00 #{primary}\n"
  end

  it 'counts two distinct approved primary signers' do
    expect { policy.check_status(valid(alice) + valid(bob)) }.not_to raise_error
  end

  it 'does not count separate subkeys twice' do
    expect { policy.check_status(valid(alice) + valid(alice, 'F' * 40)) }.to raise_error(/distinct/)
  end

  it 'rejects unexpected signers even if enough approved signatures exist' do
    expect { policy.check_status(valid(alice) + valid(bob) + valid('C' * 40)) }.to raise_error(/Unexpected/)
  end

  it 'rejects invalid, revoked or expired signatures alongside good ones' do
    %w(BADSIG EXPKEYSIG REVKEYSIG NO_PUBKEY ERRSIG).each do |event|
      expect { policy.check_status(valid(alice) + valid(bob) + "[GNUPG:] #{event}\n") }.to raise_error(/failed/)
    end
  end

  it 'fails closed without primary signer records' do
    expect { described_class.new([], 1).check_status('[GNUPG:] GOODSIG') }.to raise_error(/distinct/)
    expect { policy.check_status('[GNUPG:] VALIDSIG') }.to raise_error(/Missing primary/)
  end

  it 'rejects short fingerprints and impossible thresholds' do
    expect { described_class.new(['12345678'], 1) }.to raise_error(ArgumentError)
    expect { described_class.new([], 0) }.to raise_error(ArgumentError)
    expect { described_class.new([alice, alice], 2) }.to raise_error(ArgumentError)
  end
end
