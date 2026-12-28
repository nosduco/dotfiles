{ inputs, pkgs, ... }:
let
  ableton-wine =
    inputs.ableton-linux.packages.${pkgs.stdenv.hostPlatform.system}.default.overrideAttrs
      {
        postInstall = ''
          ln -s ${pkgs.glib.bin}/bin/gdbus ${pkgs.binutils}/bin/strings ${pkgs.inotify-tools}/bin/inotifywait $out/share/ableton-wine/bin
          substituteInPlace $out/bin/ableton-live --replace-fail 'exec "' 'cd ${pkgs.emptyDirectory} && exec "'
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
