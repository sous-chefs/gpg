# gpg_verify

Use this read-only check after installing GnuPG and before consuming a local
release. Provision a trusted public keyring independently, for example a binary
public export. Keep that keyring and the files being verified protected from
changes by untrusted users. Verification uses a temporary GnuPG home and does
not retrieve keys or consult the account's default keyring.

```ruby
gpg_verify '/srv/downloads/release.tar' do
  signature '/srv/downloads/release.tar.sig'
  keyring '/etc/keys/release.gpg'
  signer_fingerprints node['release']['approved_fingerprints']
  minimum_signers 2
end

gpg_verify '/srv/downloads/SHA256SUMS.asc' do
  keyring '/etc/keys/release.gpg'
end
```

The name supplies `path`. Omit `signature` for a clear-signed document.
Verification never extracts the signed text or marks the resource updated.
The default action is `:verify`. A missing file, invalid signature, unexpected
signer or tool error halts convergence.

By default, any key in the required `keyring` is approved and one valid signer
is sufficient. Supply full primary fingerprints to restrict approval during
key rotation. Each primary counts once towards `minimum_signers`, even when
several signing subkeys are used. Every signature must be valid and approved.
