# reaper-remote-bandui

[![License](https://img.shields.io/github/license/nikarh/reaper-remote-bandui.svg)](https://github.com/nikarh/reaper-remote-bandui)
[![CI](https://github.com/nikarh/reaper-remote-bandui/actions/workflows/ci.yml/badge.svg)](https://github.com/nikarh/reaper-remote-bandui/actions/workflows/ci.yml)
[![Current Release](https://img.shields.io/github/release/nikarh/reaper-remote-bandui.svg)](https://github.com/nikarh/reaper-remote-bandui/releases)
[![Release RSS Feed](https://img.shields.io/badge/rss-releases-ffa500?logo=rss)](https://github.com/nikarh/reaper-remote-bandui/releases.atom)
[![Main Commits RSS Feed](https://img.shields.io/badge/rss-commits-ffa500?logo=rss)](https://github.com/nikarh/reaper-remote-bandui/commits/main.atom)

> [!IMPORTANT]
> **This project is deprecated.** I'm not planning to maintain it anymore: no new features, and issues and pull
> requests are unlikely to get attention. It keeps working as it is, and the latest release stays available.
>
> Its successor is **[BandControl for REAPER](https://github.com/nikarh/reaper-bandcontrol)**, which I use, support
> and keep improving. It does what this UI does (playback, setlist, a personal in-ear mix for every band member) and
> more, with a REAPER extension and a phone app (Android for now) that talk over Bluetooth, so no Wi-Fi network or web
> server is needed.

My musical band uses an IEM setup for rehearsals and live shows.
This setup is based on a [USB audio interface](https://www.behringer.com/product.html?modelCode=P0B2J) and software mixing in [REAPER](https://www.reaper.fm/).

In REAPER we use named regions for songs and simple sends from input channels to personal channels with a hardware output for each band member.

To simplify mixing we use a web control feature of REAPER and each band member does mixing of their output from a phone. Fortunately, REAPER already includes an interface that allows doing just that - `more_me.html`. Unfortunately, though, this interface doesn't allow switching tracks or starting or stopping playback.

This project aims to fix that by providing a mobile-first web UI that provides a way to:

- Control playback
- Switch between songs (regions) and their parts (markers)
- Do an individual mix for each band member

## Repository contents

This repository contains

- Source code for REAPER remote control web UI
  | Control | Mix |
  | --- | --- |
  | ![Screenshot of a Control tab](./screenshots/Web%20-%20Control.png) | ![Screenshot of a Mix tab](./screenshots/Web%20-%20Mix.png) |
- `Mother Project.RPP` - A sample reaper project that can be used with this UI

  ![Screenshot of a REAPER project](./screenshots/Reaper%20Project.png)

## Remote UI

### Download

Each [release](https://github.com/nikarh/reaper-remote-bandui/releases/latest) has the built page,
`remote-bandui.html`, ready to copy into REAPER's web interface folder, and `Mother Project.RPP`.
`SHA256SUMS.asc` signs the checksums of the files, so you can verify a download:

```sh
base=https://github.com/nikarh/reaper-remote-bandui/releases/latest/download
curl -fL -O "$base/remote-bandui.html" -O "$base/SHA256SUMS" -O "$base/SHA256SUMS.asc"
curl -fL https://raw.githubusercontent.com/nikarh/reaper-remote-bandui/main/docs/signing-key.asc | gpg --import
gpg --verify SHA256SUMS.asc SHA256SUMS
sha256sum --check --ignore-missing SHA256SUMS
```

The signing key is "reaper-remote-bandui releases", `AB845BD96ADC6AA48CA9EBD26D5A3FAF4971E711`. Each file also has a
[provenance attestation](https://docs.github.com/en/actions/concepts/security/artifact-attestations) (which workflow
built it, from which commit), and the page one of its SBOM, `remote-bandui.html.spdx.json` (the npm packages it is
bundled from):

```sh
gh attestation verify remote-bandui.html --repo nikarh/reaper-remote-bandui
gh attestation verify remote-bandui.html --repo nikarh/reaper-remote-bandui \
  --predicate-type https://spdx.dev/Document/v2.3 --format json --jq '.[].verificationResult.statement.predicate'
```

How releases are made: [docs/releasing.md](docs/releasing.md).

### Building

Clone the project, install the dependencies, and build it with an npm command.

```
git clone https://github.com/nikarh/reaper-remote-bandui.git
npm i
npm run build
```

The built HTML file will be in `./dist/index.html`.

### Development

`npm run dev` proxies REAPER's web interface from `127.0.0.1:8080`, so run REAPER with the provided `Mother Project`
and a web interface on that port.

`npm run dev:mock` answers the requests itself with a fake REAPER (`mock/reaper.ts`) instead, and so do the end-to-end
tests: `npx playwright install chromium`, then `npm run test:e2e` (or point `PLAYWRIGHT_CHROMIUM` at an installed
Chromium instead of downloading one).

## REAPER project layout

For this UI to work, your REAPER project must follow some rules.

1. All songs are marked as regions from the beginning to the end. The region must have a name (song name). Regions should not overlap.
2. Tracks for which mixing is possible must have both

   - A hardware output
   - At least one send

   The mixing process is implemented by changing the gain of individual sends.

The example project has more tracks than just inputs and outputs so here is a brief explanation of their purpose.

- A MIDI track is used for song markers (like chorus and verse). In my experience using REAPER markers for that would cause too much of a mess (though markers are also supported by this UI).
- Click track is used for `Click source` items or simply put metronome. The global metronome usually doesn't cut it, because each band member usually prefers a different loudness for it (e.g. it's very important for a drummer but not so much for a vocalist).
- The `Audio` group is for tracks where you would put pre-recorded WAV files, like backtracks and vocal backtracks.
- The `Inputs` group is for tracks having a physical input source, like a guitar or a microphone. If any additional processing is needed (compression, eq, reverb), it should be put on these tracks.
- The `Outputs` group is for tracks with physical outputs. All of these tracks have plugins for basic hearing safety - a `-10 dB` gain and a brick-wall limiter at `0 dB`. These tracks have "Receives" from input group tracks and audio group tracks.

## Notes

When a specific song (region) is selected from the UI, it selects the region and sets the cursor to the beginning of the region. Selecting the region allows stopping the playback automatically when the region ends. For REAPER to stop the playback automatically you need to check `Preferences` -> `Audio` -> `Playback` -> `[x] Stop playback at end of loop if repeat is disabled.` and disable repeat in your project.
