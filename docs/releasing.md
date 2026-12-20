# Releasing

## How a release happens

Run the **Release** workflow on `main` (Actions → Release → patch / minor / major). It takes the newest `vX.Y.Z` tag,
bumps the chosen part, and:

1. **Build** (a read-only token, no secrets): checks, type-checks and builds the page from the tip of `main` (it
   refuses any other branch), and writes the SBOM of the page with Syft from `package-lock.json` (the npm packages the
   page is bundled from, without the development ones).
2. **Attest** (GitHub's OIDC token only): signs a provenance attestation of every file and an SBOM attestation of the
   page, with the workflow's Sigstore identity.
3. **Sign** (the GPG key only, in the `release` environment, no token): writes `SHA256SUMS` and its detached signature
   `SHA256SUMS.asc` with `scripts/sign-release.sh`.
4. **Upload** (`contents: write` only): tags the built commit and creates the GitHub release with the files and notes
   generated from the pull requests since the last release.

The tools the build runs (npm and the packages it installs, Syft) never run in a job that holds a credential, and each
credential has a job of its own.

Asset names never change, so `https://github.com/nikarh/reaper-remote-bandui/releases/latest/download/<name>` always
points at the newest file:

| Asset | Contents |
| --- | --- |
| `remote-bandui.html` | The web UI, one self-contained page |
| `remote-bandui.html.spdx.json` | Its SBOM (SPDX 2.3 JSON, by Syft): the npm packages it is bundled from |
| `Mother Project.RPP` | The sample REAPER project the UI expects |
| `LICENSE` | MIT |
| `SHA256SUMS`, `SHA256SUMS.asc` | Checksums of all of the above and their detached GPG signature |

Dependabot's pull requests are merged by the **Auto-merge** workflow once every required check is green, except
GitHub Actions updates, which are merged by hand.

## One-time setup

### The `release` environment

The `release` environment (Settings → Environments) only allows the `main` branch and `v*` tags, and holds the signing
key:

| Secret | Value |
| --- | --- |
| `GPG_PRIVATE_KEY` | ASCII armored private key that signs `SHA256SUMS` |
| `GPG_PASSPHRASE` | Its passphrase |

### GPG signing key

"reaper-remote-bandui releases" (`AB845BD96ADC6AA48CA9EBD26D5A3FAF4971E711`, ed25519, until 2029-12-19) is in the
maintainer's GPG keyring, its passphrase in the desktop keyring (`secret-tool lookup service
reaper-remote-bandui-release-gpg`). The public key is [`signing-key.asc`](signing-key.asc). To set the secrets again:

```sh
secret-tool lookup service reaper-remote-bandui-release-gpg \
  | gh secret set GPG_PASSPHRASE --env release --repo nikarh/reaper-remote-bandui
secret-tool lookup service reaper-remote-bandui-release-gpg \
  | gpg --batch --pinentry-mode loopback --passphrase-fd 0 --armor \
    --export-secret-keys AB845BD96ADC6AA48CA9EBD26D5A3FAF4971E711 \
  | gh secret set GPG_PRIVATE_KEY --env release --repo nikarh/reaper-remote-bandui
```
