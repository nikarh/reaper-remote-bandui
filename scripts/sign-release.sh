#!/usr/bin/env bash
# The Release workflow's sign job: the only place the signing key is used. Runs nothing but coreutils and gpg, on the
# files the build job hands over.
#
#   scripts/sign-release.sh <release files dir> <out dir>
#
# Writes <out>/SHA256SUMS (the checksums of the release files) and <out>/SHA256SUMS.asc, its detached signature.
#
# Needs the key in gpg's keyring, its passphrase in GPG_PASSPHRASE.
set -euo pipefail

if [[ $# -ne 2 ]]; then
  echo "usage: $0 <release files dir> <out dir>" >&2
  exit 2
fi
release=$1 out=$2
mkdir -p "${out}"

# Only plain files, no links.
for file in "${release}"/*; do
  if [[ ! -f "${file}" || -L "${file}" ]]; then
    echo "::error::refusing to sign ${file}"
    exit 1
  fi
done

(cd "${release}" && sha256sum -- *) >"${out}/SHA256SUMS"
gpg --batch --yes --pinentry-mode loopback --passphrase-fd 0 \
  --armor --detach-sign --output "${out}/SHA256SUMS.asc" "${out}/SHA256SUMS" <<<"${GPG_PASSPHRASE}"
cat "${out}/SHA256SUMS"
