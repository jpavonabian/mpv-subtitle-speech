{
  description = "Speak mpv's subtitles through speech-dispatcher (for screen reader users)";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { self, nixpkgs }:
    let
      systems = [ "x86_64-linux" "aarch64-linux" ];
      forAllSystems = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});
    in
    {
      packages = forAllSystems (pkgs: rec {
        # An mpv script, for programs.mpv.scripts (Home Manager) or
        # pkgs.mpv.override { scripts = [ ... ]; }
        subtitle-speech = pkgs.mpvScripts.buildLua {
          pname = "mpv-subtitle-speech";
          version = "0.1.0";
          src = ./.;
          scriptPath = "subtitle_speech.lua";
          meta = {
            description = "Speak mpv's subtitles through speech-dispatcher";
            homepage = "https://github.com/jpavonabian/mpv-subtitle-speech";
            license = pkgs.lib.licenses.gpl3Plus;
          };
        };
        default = subtitle-speech;
      });
    };
}
