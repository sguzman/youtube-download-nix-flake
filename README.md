# YouTube Download Nix Flake

A small, reproducible command-line downloader using yt-dlp, FFmpeg and Deno. No global installation, npm, or custom Python environment required. Download only content you have permission to save.

## Quick start

```sh
git clone https://github.com/sguzman/youtube-download-nix-flake.git
cd youtube-download-nix-flake
nix run .#jerma-gta6-2
```

Or run directly from any directory:

```sh
nix run github:sguzman/youtube-download-nix-flake#jerma-gta6-2
```

Jerma downloads go into `$HOME/Videos/youtube/jerma/` (on sguzman’s desktop, `/home/sguzman/Videos/youtube/jerma/`), regardless of the current directory. The generic downloader uses `./downloads/` relative to your current working directory. yt-dlp creates the destination as needed. Rerun the same command after a network interruption to resume where supported. Video files and partial downloads are ignored by Git.

## Jerma — Grand Theft Auto VI

Each preset downloads only the selected full stream into the Jerma directory. For any other Jerma video, run `nix run .#jerma -- URL`. Part 2 is the recommended starting point if you already watched Part 1.

| Part | Command | Source |
| --- | --- | --- |
| 2 | `nix run .#jerma-gta6-2` | [YouTube](https://www.youtube.com/watch?v=vsXFw0WVbBg) |
| 1 | `nix run .#jerma-gta6-1` | [YouTube](https://www.youtube.com/watch?v=KtsHy2BK1jE) |
| 3 | `nix run .#jerma-gta6-3` | [YouTube](https://www.youtube.com/watch?v=T9xql-1EXfo) |
| 4 | Not yet pinned | [Archive channel](https://www.youtube.com/@jermastreamarchive/videos) |
| 5 | `nix run .#jerma-gta6-5` | [YouTube](https://www.youtube.com/watch?v=tH6bWPf7q_8) |
| 6 | `nix run .#jerma-gta6-6` | [YouTube](https://www.youtube.com/watch?v=dMShSWah7d0) |

Part 4 is listed by the archive but its exact video ID was not independently located. Use the `jerma` app with its URL once known.

## Download anything

```sh
nix run . -- 'https://www.youtube.com/watch?v=VIDEO_ID'
nix run .#jerma -- 'https://www.youtube.com/watch?v=VIDEO_ID'
nix run .#download -- -F 'https://www.youtube.com/watch?v=VIDEO_ID'
nix run .#jerma-gta6-2 -- --quality 720p
nix run .#jerma-gta6-2 -- -P /path/to/videos
```

Defaults: up to 1080p, separate video/audio merged without re-encoding into MKV when needed, resumable downloads, no overwrites, retries, no automatic playlist downloads. Pass additional yt-dlp flags to override defaults (including `-f` for a custom format selector). For a faster connection or more storage, pass `-f 'bv*+ba/b'` for unrestricted quality. To list available formats without downloading, use `-F`. Use `nix develop` for direct access to yt-dlp, FFmpeg and Deno.

## Video quality

Every download defaults to the best available video at or below **1080p**. To choose another maximum resolution for one invocation, put `--quality` first after the Nix `--` separator. Both `720p` and `720` are accepted.

```sh
nix run .#jerma-gta6-2 -- --quality 720p
nix run .#jerma-gta6-3 -- --quality 480p
nix run .#jerma-gta6-5 -- --quality 1440p
nix run .#jerma -- --quality 720p URL
nix run . -- --quality 2160p URL
```

To persist an individual preset’s default, edit its entry in `flake.nix`, for example:

```nix
jerma-gta6-2 = { id = "vsXFw0WVbBg"; quality = 720; };
```

Leave `quality` out to inherit 1080p. A command-line `--quality` overrides that preset for the current invocation. yt-dlp chooses an available format at or below the requested height; this does not upscale or transcode footage. Existing completed files are not replaced automatically, and changing quality is best done before starting a download (rerun with the same quality to resume).

## Reproducibility

Nixpkgs is locked to the same `nixos-26.05` revision as Aevral, Lemora, Open City Project and Lisp Game Lab. The packaged yt-dlp includes the EJS solver, a pinned Deno runtime, and FFmpeg support. The exact input pin maximizes reuse of matching local store paths and binary substitutes; cache hits depend on the machine.

```sh
nix flake check
nix run .#download -- --version
nix run .#jerma-gta6-2 -- --simulate
```

The smoke check exercises the packaged tools without downloading media. The quality check uses a fake yt-dlp to verify defaults, preset settings, overrides and invalid arguments without a network request. The simulation checks live YouTube extraction separately. If YouTube changes its protocol, update the lock deliberately with `nix flake update nixpkgs`.
