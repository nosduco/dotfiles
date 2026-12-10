{
  lib,
  osConfig,
  pkgs,
  ...
}:
let
  ollama = osConfig.services.ollama;
  vial = pkgs.symlinkJoin {
    inherit (pkgs.vial) pname version meta;
    paths = [ pkgs.vial ];
    nativeBuildInputs = [ pkgs.makeWrapper ];
    postBuild = "wrapProgram $out/bin/Vial --set QT_SCALE_FACTOR 2";
  };
in
{
  # obsidian
  programs.obsidian.package = pkgs.obsidian.override { commandLineArgs = "--disable-gpu"; };

  # battle.net
  programs.steam.config.nonSteamApps."Battle.net".id = 2882025012;

  # firefox
  programs.firefox.profiles.default.settings."media.hardware-video-decoding.force-enabled" = true;

  # prismlauncher
  programs.prismlauncher.settings = {
    MinMemAlloc = 8000;
    MaxMemAlloc = 16000;
  };

  # voxtype
  services.voxtype.settings.whisper = {
    model = "${pkgs.fetchurl {
      url = "https://huggingface.co/ggerganov/whisper.cpp/resolve/main/ggml-large-v3-turbo.bin";
      hash = "sha256-H8cPd0046xaZk6w5Huo1fvR8iHV+9y7llDh5t+jivGk=";
    }}";
    gpu_isolation = true;
  };

  # pi
  programs.pi-coding-agent = {
    models.providers.ollama = {
      baseUrl = "http://${ollama.host}:${toString ollama.port}/v1";
      api = "openai-completions";
      apiKey = "ollama";
      models = [
        {
          id = "qwen3.8:27b";
          contextWindow = lib.toInt ollama.environmentVariables.OLLAMA_CONTEXT_LENGTH;
          reasoning = true;
          input = [
            "text"
            "image"
          ];
        }
      ];
    };
    settings = {
      defaultProvider = "ollama";
      defaultModel = "qwen3.8:27b";
    };
  };

  # apps
  home.packages = [
    pkgs.nvtopPackages.nvidia
    pkgs.oversteer
    vial
  ];
}
