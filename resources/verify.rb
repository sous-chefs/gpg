unified_mode true
provides :gpg_verify

property :path, String, name_property: true
property :signature, String
property :keyring, String, required: true
property :signer_fingerprints, Array, default: []
property :minimum_signers, Integer, default: 1

action :verify do
  verification = Gpg::Verification.new(new_resource.signer_fingerprints, new_resource.minimum_signers)
  verification.verify(new_resource.path, new_resource.signature, new_resource.keyring)
end
