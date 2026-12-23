{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.programs.steam;
in
{
  options.programs.steam.lsfg-vk.enable =
    lib.mkEnableOption "Lossless Scaling frame generation (lsfg-vk)";

  config = lib.mkIf cfg.enable {
    nixpkgs.config.allowUnfreePackages = [
      "steam"
      "steam-unwrapped"
    ]
    ++ lib.optionals cfg.lsfg-vk.enable [
      "lsfg-vk"
      "lsfg-vk-ui"
    ];

    programs = {
      steam = {
        localNetworkGameTransfers.openFirewall = true;
        remotePlay.openFirewall = true;

        extraCompatPackages = [ pkgs.proton-ge-bin ];
      };

      gamescope = {
        enable = true;
        args = [
          "--fullscreen"
          "--force-grab-cursor"
        ];
      };
    };

    environment = {
      sessionVariables.PROTON_ENABLE_WAYLAND = 1;

      systemPackages = [
        pkgs.mangohud

        # Avoid Steam's LD_PRELOAD causing Gamescope to stutter after about 24 minutes.
        (pkgs.writeShellScriptBin "mygamescope" ''
          LD_PRELOAD="" exec gamescope "$@"
        '')
      ]
      # Needs Lossless Scaling installed from Steam, on its `lsfg-vk` beta branch.
      # refer: https://lsfg-vk.dev/docs/getting-started/
      ++ lib.optionals cfg.lsfg-vk.enable [
        pkgs.lsfg-vk
        pkgs.lsfg-vk-ui
      ];
    };
  };
}
