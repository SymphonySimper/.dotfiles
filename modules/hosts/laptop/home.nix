{ pkgs, ... }: {
  imports = [ ../../users/symph/home.nix ];

  desktop.enable = true;

  theme.fonts.enable = true;
  theme.gtk.enable = true;

  dev.android.enable = true;
  dev.go.enable = true;
  dev.json.enable = true;
  dev.markdown.enable = true;
  dev.nix.enable = true;
  dev.python.enable = true;
  dev.rust.enable = true;
  dev.toml.enable = true;
  dev.typst.enable = true;
  dev.web.enable = true;
  dev.yaml.enable = true;

  programs.bitwarden.enable = true;
  programs.chromium.enable = true;
  programs.clipboard.enable = true;
  programs.discord.enable = true;
  programs.gh.enable = true;
  programs.hex.enable = true;
  programs.kitty.enable = true;

  programs.btop.gpu.amd = true;

  programs.git.user = {
    name = "SymphonySimper";
    email = "50240805+SymphonySimper@users.noreply.github.com";
  };

  # AI
  programs.ai.mcp = {
    enable = true;
    baku.enable = true;
    browse.enable = true;
  };

  programs.antigravity-cli.enable = true;
  programs.claude-code.enable = true;
  programs.opencode.enable = true;
  programs.t3code.enable = true;

  home.packages = [
    pkgs.libreoffice
  ];
}
