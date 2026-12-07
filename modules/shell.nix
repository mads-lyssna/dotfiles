{
  config,
  lib,
  pkgs,
  ...
}:

{
  home.sessionVariables = {
    GH_COLOR_LABELS = "1";
    MANPAGER = "sh -c 'col -bx | bat -l man -p'";
    PNPM_CONFIG_STORE_DIR = "${config.home.homeDirectory}/Library/pnpm/store";
    RG_COLORS = lib.concatStringsSep ":" [
      "path:fg:0x8a,0xad,0xf4"
      "line:fg:0xa6,0xda,0x95"
      "column:fg:0xee,0xd4,0x9f"
      "match:fg:0xed,0x87,0x96"
      "match:style:bold"
    ];
  };

  catppuccin.zsh-syntax-highlighting.enable = false;

  programs.zsh = {
    enable = true;
    enableCompletion = true;
    autosuggestion = {
      enable = true;
      highlight = "fg=#6e738d";
    };
    syntaxHighlighting.enable = true;

    history = {
      size = 10000;
      save = 10000;
      share = true;
      ignoreDups = true;
      ignoreSpace = true;
    };

    profileExtra = ''
      if [[ -x /opt/homebrew/bin/brew ]]; then
        eval "$(/opt/homebrew/bin/brew shellenv)"
      fi
    '';

    shellAliases = {
      # Tool swaps
      cat = "bat --paging=never";
      less = "bat";
      ls = "eza --group-directories-first";
      ll = "eza -la --group-directories-first --git";
      tree = "eza --tree --level=2";

      # Convenience
      c = "clear";
      fr = "fresh";
      rmf = "rm -rf";
      pn = "pnpm";
      z = "zed";

      # Git
      g = "git";
      lg = "lazygit";
      gs = "git status";
      ga = "git add";
      gaa = "git add --all";
      gc = "git commit -m";
      gaac = "git add --all && git commit -m";
      grm = "git rm";
      gb = "git branch";
      gab = "git checkout -b";
      gcb = "git checkout";
      grmb = "git branch -D";
      grmrb = "git push origin --delete";
      grmtag = "git tag -d";
      gdis = "git checkout --";
      glog = "git log --graph";
      gpull = "git pull";
      grpull = "git fetch && git rebase";
      gpush = "git push";
      gpushf = "git push --force-with-lease --force-if-includes";
      greset = "git reset HEAD~1";
      grecommit = "git commit --amend -C HEAD";
      gcp = "git cherry-pick";
      gr = "git rebase";
      gf = "git fetch";
      gbclean = "git branch --merged main | grep -v '^[* ]*main$' | xargs -r git branch -d";

      # Shortcuts
      awsagents = "aws sso login --profile agents --use-device-code";
    };

    initContent = ''
      if [[ -r /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh ]]; then
        source /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh
      fi

      setopt AUTO_CD INTERACTIVE_COMMENTS EXTENDED_GLOB NO_BEEP
      zstyle ':completion:*' menu select
      zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'

      source ${
        pkgs.runCommand "devenv-hook.zsh" { } ''
              ${lib.getExe pkgs.devenv} hook zsh -- --no-tui > "$out"
              substituteInPlace "$out" --replace-fail '    local previous_exit_status=$?' '    local previous_exit_status=$?
          [[ ''${_devenv_checked_pwd:-} != "$PWD" ]] || return $previous_exit_status
          _devenv_checked_pwd=$PWD'
        ''
      }
    '';
  };

  programs.starship = {
    enable = true;
    enableZshIntegration = true;
    settings = {
      format = "$directory$git_branch$nix_shell$cmd_duration$status$line_break$character";
      character = {
        success_symbol = "[❯](peach)";
        error_symbol = "[❯](red)";
      };
      directory = {
        style = "bold lavender";
        read_only = " 󰌾";
      };
      git_branch = {
        style = "bold mauve";
        symbol = " ";
        truncation_length = 32;
        truncation_symbol = "…";
      };
      git_commit.tag_symbol = "  ";
      git_status.disabled = true;
      package.symbol = "󰏗 ";
      nodejs.symbol = "󰎙 ";
      python.symbol = " ";
      ruby.symbol = " ";
      nix_shell.symbol = " ";
      aws = {
        symbol = "󰸏 ";
        format = "on [$symbol($profile )]($style)";
      };
    };
  };

  programs.fzf = {
    enable = true;
    enableZshIntegration = true;
  };

  programs.bat = {
    enable = true;
    config.pager = "less -FR";
  };

  programs.eza = {
    enable = true;
    enableZshIntegration = true;
  };

}
