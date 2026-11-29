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
nix run .#jerma-gta6-2 -- -f 'bv*[height<=720]+ba/b[height<=720]'
nix run .#jerma-gta6-2 -- -P /path/to/videos
```

Defaults: up to 1080p, separate video/audio merged without re-encoding into MKV when needed, resumable downloads, no overwrites, retries, no automatic playlist downloads. Additional yt-dlp flags override defaults. For a faster connection or more storage, pass `-f 'bv*+ba/b'` for unrestricted quality. To list available formats without downloading, use `-F`. Use `nix develop` for direct access to yt-dlp, FFmpeg and Deno.

## Reproducibility

Nixpkgs is locked to the same `nixos-26.05` revision as Aevral, Lemora, Open City Project and Lisp Game Lab. The packaged yt-dlp includes the EJS solver, a pinned Deno runtime, and FFmpeg support. The exact input pin maximizes reuse of matching local store paths and binary substitutes; cache hits depend on the machine.

```sh
nix flake check
nix run .#download -- --version
nix run .#jerma-gta6-2 -- --simulate
```

The smoke check exercises the packaged tools without downloading media. The simulation checks live YouTube extraction separately. If YouTube changes its protocol, update the lock deliberately with `nix flake update nixpkgs`.
