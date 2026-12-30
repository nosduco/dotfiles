{ inputs, pkgs, ... }:
let
  upstream = inputs.ableton-linux.packages.${pkgs.stdenv.hostPlatform.system};
  wine = upstream.wine-d2d1-nspa.overrideAttrs (old: {
    patches = (old.patches or [ ]) ++ [ ../../../config/ableton/patches/keep-foreground.patch ];
  });
  # prefix refresh, wine cannot tell store updates apart
  version = builtins.hashString "sha256" "${wine}${inputs.ableton-linux}";
  refresh = ''
    stamp="$HOME/.wine-ableton/.nix-wine"
    if [ "$(cat "$stamp" 2>/dev/null)" != "${version}" ] && ! pgrep -f "ableton-wine-.*wineserver" >/dev/null; then
      "$ABLETON_WINE_ROOT/share/ableton-wine/scripts/setup-prefix.sh" --refresh && echo "${version}" >"$stamp" ||
        notify-send -u critical Ableton "Prefix refresh failed"
    fi
  '';
  ableton-wine =
    (upstream.default.override {
      inherit wine;
      pipeasio = upstream.pipeasio.override { inherit wine; };
    }).overrideAttrs
      {
        postInstall = ''
          ln -s ${pkgs.glib.bin}/bin/gdbus ${pkgs.binutils}/bin/strings ${pkgs.inotify-tools}/bin/inotifywait $out/share/ableton-wine/bin
          substituteInPlace $out/bin/ableton-live --replace-fail 'exec "' '${refresh}cd ${pkgs.emptyDirectory} && exec "'
        '';
      };
in
{
  # ableton
  home.packages = [ ableton-wine ];
  xdg.dataFile."ableton-wine/runtime" = {
    source = ableton-wine;
    force = true;
  };

  # backup
  backup.sources = [ ".wine-ableton" ];
  backup.ignores = [ "/drive_c/ProgramData/Ableton" ];
}
