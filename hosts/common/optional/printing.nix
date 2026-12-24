{ pkgs, ... }:
{
  # printing
  services.printing = {
    enable = true;
    drivers = [ pkgs.hplip ];
    browsed.enable = false;
  };
  programs.system-config-printer.enable = true;
  hardware.printers = {
    ensurePrinters = [
      {
        name = "HP-DeskJet-2700-series";
        description = "HP DeskJet 2700 series";
        deviceUri = "hp:/net/DeskJet_2700_series?hostname=HP28C5C89717BD.local";
        model = "HP/hp-deskjet_2700_series.ppd.gz";
      }
    ];
    ensureDefaultPrinter = "HP-DeskJet-2700-series";
  };

  # scanning
  hardware.sane = {
    enable = true;
    extraBackends = [ pkgs.sane-airscan ];
    disabledDefaultBackends = [ "escl" ];
  };
  environment.etc."sane.d/airscan.conf".text = ''
    [devices]
    "HP DeskJet 2700" = http://HP28C5C89717BD.local:8080/eSCL

    [options]
    discovery = disable
  '';

  # discovery
  services.avahi = {
    enable = true;
    nssmdns4 = true;
  };
}
