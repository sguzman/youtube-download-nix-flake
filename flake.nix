{
  description = "Reproducible, resumable video downloads with yt-dlp";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";

  outputs = { self, nixpkgs }:
    let
      systems = [ "x86_64-linux" "aarch64-linux" ];
      forAllSystems = nixpkgs.lib.genAttrs systems;
      videos = {
        jerma-gta6-1 = { id = "KtsHy2BK1jE"; };
        jerma-gta6-2 = { id = "vsXFw0WVbBg"; };
        jerma-gta6-3 = { id = "T9xql-1EXfo"; };
        jerma-gta6-5 = { id = "tH6bWPf7q_8"; };
        jerma-gta6-6 = { id = "dMShSWah7d0"; };
      };
      # Each preset may set quality = 720; (maximum video height).
      defaultQuality = 1080;
      makeDownloader = pkgs: { name, quality ? defaultQuality, destination, extraArgs ? [],
                               ytDlp ? pkgs.lib.getExe pkgs.yt-dlp }:
        assert builtins.isInt quality && quality > 0;
        pkgs.writeShellScriptBin name ''
          quality=${toString quality}
          if [[ $# -gt 0 && "$1" == --quality ]]; then
            if [[ $# -lt 2 || ! "$2" =~ ^[1-9][0-9]*p?$ ]]; then
              echo "Usage: --quality HEIGHT (e.g. 720p or 1080)" >&2
              exit 2
            fi
            quality="''${2%p}"
            shift 2
          fi
          exec ${ytDlp} \
            --ignore-config \
            --no-playlist \
            --continue \
            --no-overwrites \
            --retries 20 \
            --fragment-retries 20 \
            --format "bv*[height<=$quality]+ba/b[height<=$quality]" \
            --merge-output-format mkv \
            --paths "${destination}" \
            --output '%(title).180B [%(id)s].%(ext)s' \
            "$@" ${pkgs.lib.escapeShellArgs extraArgs}
        '';
      makePackages = system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
          download = makeDownloader pkgs { name = "download"; destination = "$PWD/downloads"; };
          jerma = makeDownloader pkgs { name = "jerma"; destination = "$HOME/Videos/youtube/jerma"; };
          presets = builtins.mapAttrs (name: video:
            makeDownloader pkgs {
              inherit name;
              quality = video.quality or defaultQuality;
              destination = "$HOME/Videos/youtube/jerma";
              extraArgs = [ "--" "https://www.youtube.com/watch?v=${video.id}" ];
            }
          ) videos;
        in presets // { inherit download jerma; default = download; };
    in {
      packages = forAllSystems makePackages;
      apps = forAllSystems (system:
        let packages = self.packages.${system};
        in builtins.mapAttrs (name: package: {
          type = "app";
          program = "${package}/bin/${if name == "default" then "download" else name}";
        }) packages);
      devShells = forAllSystems (system:
        let pkgs = nixpkgs.legacyPackages.${system};
        in {
          default = pkgs.mkShell {
            packages = [ pkgs.yt-dlp pkgs.ffmpeg-headless pkgs.deno ];
          };
        });
      checks = forAllSystems (system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
          packages = self.packages.${system};
          fakeYtDlp = pkgs.writeShellScript "fake-yt-dlp" ''
            printf '%s\n' "$@"
          '';
          testDefault = makeDownloader pkgs {
            name = "test-default"; destination = "$PWD/downloads"; ytDlp = fakeYtDlp;
          };
          testPreset = makeDownloader pkgs {
            name = "test-preset"; quality = 480; destination = "$HOME/Videos/youtube/jerma";
            ytDlp = fakeYtDlp; extraArgs = [ "--" "https://www.youtube.com/watch?v=test" ];
          };
        in {
          quality = pkgs.runCommand "downloader-quality" { } ''
            ${testDefault}/bin/test-default | grep -Fx 'bv*[height<=1080]+ba/b[height<=1080]'
            ${testDefault}/bin/test-default --quality 720p | grep -Fx 'bv*[height<=720]+ba/b[height<=720]'
            ${testPreset}/bin/test-preset | grep -Fx 'bv*[height<=480]+ba/b[height<=480]'
            ${testPreset}/bin/test-preset --quality 1440 --simulate > args
            grep -Fx 'bv*[height<=1440]+ba/b[height<=1440]' args
            grep -Fx -- '--simulate' args
            grep -Fx 'https://www.youtube.com/watch?v=test' args
            if ${testPreset}/bin/test-preset --quality invalid; then exit 1; fi
            if ${testPreset}/bin/test-preset --quality; then exit 1; fi
            touch "$out"
          '';
          smoke = pkgs.runCommand "downloader-smoke" { } ''
            ${packages.download}/bin/download --version
            ${packages.download}/bin/download --help > /dev/null
            ${packages.jerma}/bin/jerma --version
            grep -F 'Videos/youtube/jerma' ${packages.jerma}/bin/jerma
            ${pkgs.lib.getExe pkgs.deno} --version
            ${pkgs.ffmpeg-headless}/bin/ffmpeg -version
            ${pkgs.lib.concatStringsSep "\n" (pkgs.lib.mapAttrsToList (name: _: ''
              ${packages.${name}}/bin/${name} --version
              grep -F 'https://www.youtube.com/watch?v=${videos.${name}.id}' ${packages.${name}}/bin/${name}
            '') videos)}
            touch "$out"
          '';
        });
    };
}
