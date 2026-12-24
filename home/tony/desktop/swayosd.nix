{ colors, pkgs, ... }:
{
  # swayosd
  services.swayosd = {
    enable = true;
    stylePath = pkgs.writeText "swayosd.css" ''
      window#osd {
        border-radius: 10px;
        border: 2px solid ${colors.accent};
        background: ${colors.base};
      }
      window#osd image,
      window#osd label {
        color: ${colors.text};
      }
      window#osd progressbar,
      window#osd segmentedprogress {
        min-height: 14px;
        border-radius: 10px;
      }
      window#osd trough,
      window#osd segment {
        background: ${colors.surface0};
      }
      window#osd progress,
      window#osd segment.active {
        background: ${colors.accent};
      }
    '';
  };
}
