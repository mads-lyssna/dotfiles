{
  config,
  pkgs,
  homeDirectory,
  agents,
  ...
}:

let
  dotfiles = "${homeDirectory}/dotfiles";
  mkLink = path: config.lib.file.mkOutOfStoreSymlink "${dotfiles}/${path}";
  sysCommand = pkgs.writeShellApplication {
    name = "sys";
    runtimeInputs = [ pkgs.gum ];
    text = ''
      exec "$HOME/dotfiles/bin/sys" "$@"
    '';
  };
in
{
  home.username = baseNameOf homeDirectory;
  home.homeDirectory = homeDirectory;
  home.stateVersion = "25.11";

  programs.home-manager.enable = true;

  services.home-manager.autoExpire = {
    enable = true;
    timestamp = "-30 days";
    frequency = "weekly";
    store.cleanup = true;
  };

  catppuccin = {
    enable = true;
    autoEnable = true;
    flavor = "macchiato";
    accent = "mauve";
  };

  # Modules
  imports = [
    ./modules/editor.nix
    ./modules/git.nix
    ./modules/mise.nix
    ./modules/shell.nix
    ./modules/ssh.nix
  ];

  # Packages
  home.packages = with pkgs; [
    # Shell
    starship

    # CLI tools
    bat
    ripgrep
    fd
    fzf
    dust
    _1password-cli
    sysCommand

    # Development
    devenv
    nixfmt

    # Git
    lazygit

    # Work Services
    awscli2
    heroku
    terraform
  ];

  home.sessionVariables.COLORTERM = "truecolor";

  # Config files
  home.file = {
    # CLI
    ".config/devenv/config.yaml".source = mkLink "configs/devenv/config.yaml";
    ".config/worktrunk/config.toml".source = mkLink "configs/worktrunk.toml";

    # Pi
    ".pi/agent" = {
      source = "${agents}";
      recursive = true;
    };
    ".pi/agent/settings.json".source = mkLink "configs/pi/settings.json";
    ".pi/agent/keybindings.json".source = mkLink "configs/pi/keybindings.json";
    ".pi/agent/mcp.json".source = mkLink "configs/pi/mcp.json";
    ".pi/agent/pipkin/config.json".source = mkLink "configs/pi/pipkin.json";
    ".pi/agent/extensions/subagent/config.json".source = mkLink "configs/pi/subagent.json";
    ".pi/agent/agents/explore.md".source = mkLink "configs/pi/agents/explore.md";
    ".pi/agent/agents/review.md".source = mkLink "configs/pi/agents/review.md";

    # Zed
    ".config/zed/settings.json".source = mkLink "configs/zed/settings.json";
    ".config/zed/keymap.json".source = mkLink "configs/zed/keymap.json";

    # macOS apps
    ".config/rex/init.lua".source = mkLink "configs/rex.lua";
    ".config/rex/themes/catppuccin-${config.catppuccin.flavor}.conf".source =
      "${config.catppuccin.sources.ghostty}/catppuccin-${config.catppuccin.flavor}.conf";
    ".hammerspoon/init.lua".source = mkLink "configs/hammerspoon.lua";
  };
}
