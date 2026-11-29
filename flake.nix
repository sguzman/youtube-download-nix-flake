{
  description = "Reproducible, resumable video downloads with yt-dlp";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";

  outputs = { self, nixpkgs }:
    let
      systems = [ "x86_64-linux" "aarch64-linux" ];
      forAllSystems = nixpkgs.lib.genAttrs systems;
      videos = {
        jerma-gta6-1 = "KtsHy2BK1jE";
        jerma-gta6-2 = "vsXFw0WVbBg";
        jerma-gta6-3 = "T9xql-1EXfo";
        jerma-gta6-5 = "tH6bWPf7q_8";
        jerma-gta6-6 = "dMShSWah7d0";
      };
      makePackages = system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
          download = pkgs.writeShellScriptBin "download" ''
            exec ${pkgs.lib.getExe pkgs.yt-dlp} \
              --ignore-config \
              --no-playlist \
              --continue \
              --no-overwrites \
              --retries 20 \
              --fragment-retries 20 \
              --format 'bv*[height<=1080]+ba/b[height<=1080]' \
              --merge-output-format mkv \
              --paths "$PWD/downloads" \
              --output '%(title).180B [%(id)s].%(ext)s' \
              "$@"
          '';
          jerma = pkgs.writeShellScriptBin "jerma" ''
            exec ${download}/bin/download --paths "$HOME/Videos/youtube/jerma" "$@"
          '';
          presets = builtins.mapAttrs (name: id:
            pkgs.writeShellScriptBin name ''
              exec ${jerma}/bin/jerma "$@" -- 'https://www.youtube.com/watch?v=${id}'
            ''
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
        in {
          smoke = pkgs.runCommand "downloader-smoke" { } ''
            ${packages.download}/bin/download --version
            ${packages.download}/bin/download --help > /dev/null
            ${packages.jerma}/bin/jerma --version
            grep -F 'Videos/youtube/jerma' ${packages.jerma}/bin/jerma
            ${pkgs.lib.getExe pkgs.deno} --version
            ${pkgs.ffmpeg-headless}/bin/ffmpeg -version
            ${pkgs.lib.concatStringsSep "\n" (pkgs.lib.mapAttrsToList (name: _: ''
              ${packages.${name}}/bin/${name} --version
              grep -F 'https://www.youtube.com/watch?v=${videos.${name}}' ${packages.${name}}/bin/${name}
            '') videos)}
            touch "$out"
          '';
        });
    };
}
