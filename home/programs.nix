{
  config,
  pkgs,
  fast,
  userConfig,
  ...
}:

{
  # Fast-moving tools come from their own nixpkgs input (see packages.nix):
  # `nix flake update nixpkgs-toolchains` moves go, uv, bun and pnpm;
  # `nix flake update nixpkgs-clis` moves typst and claude-code;
  # `nix flake update nixpkgs-terminal` moves neovim, zellij, oh-my-posh and ghostty.
  programs.go.package = fast.toolchains.go;
  programs.uv.package = fast.toolchains.uv;
  programs.bun.package = fast.toolchains.bun;
  # GUI apps launched from the Dock (T3 Code) lack NIX_SSL_CERT_FILE, and the
  # nixpkgs claude wrapper only falls back to it, so TLS fails there. Default it.
  # Keep pname/version: the home-manager module checks the version.
  programs.claude-code.package =
    let
      base = fast.clis.claude-code;
    in
    pkgs.symlinkJoin {
      pname = "claude-code";
      inherit (base) version meta;
      paths = [ base ];
      nativeBuildInputs = [ pkgs.makeWrapper ];
      postBuild = ''
        wrapProgram $out/bin/claude \
          --set-default NODE_EXTRA_CA_CERTS /etc/ssl/certs/ca-certificates.crt
      '';
    };
  programs.neovim.package = fast.terminal.neovim-unwrapped;
  programs.zellij.package = fast.terminal.zellij;
  programs.oh-my-posh.package = fast.terminal.oh-my-posh;

  programs.direnv = {
    nix-direnv.enable = true;
    config.global.hide_env_diff = true;
  };

  programs.git = {
    signing = {
      format = "ssh";
      key = "~/.ssh/${userConfig.ssh.github}.pub";
      signByDefault = true;
    };
    settings = {
      user = {
        name = userConfig.git.name;
        email = userConfig.git.email;
      };
      init.defaultBranch = "main";
      push.autoSetupRemote = true;
      fetch.prune = true;
      # signByDefault covers tags too, and a signed `git tag v1` asks for a message.
      tag.gpgSign = false;
    };
    ignores = [
      ".DS_Store"
      ".direnv/"
    ];
  };

  # nixpkgs' ghostty is Linux-only; ghostty-bin is the macOS build.
  programs.ghostty = {
    package = fast.terminal.ghostty-bin;
    clearDefaultKeybinds = false;
    settings = {
      background = "000000";
      font-size = 21;
    };
  };

  programs.bun.enableGitIntegration = false;

  programs.dircolors.enableZshIntegration = true;

  # Aliases live in home/zsh/aliases.nix.
  programs.eza.enableZshIntegration = false;

  programs.fzf = {
    enableZshIntegration = true; # sources key-bindings.zsh and completion.zsh (HM order 910)
    defaultOptions = [
      "--height 40%"
      "--layout=reverse"
      "--border"
      "--info=inline"
    ];
    defaultCommand = "fd --type f --hidden --follow --exclude .git";
    fileWidget.command = config.programs.fzf.defaultCommand; # FZF_CTRL_T_COMMAND
  };

  programs.zoxide = {
    enableZshIntegration = true;
    options = [
      "--cmd"
      "cd"
    ]; # replaces `alias cd=z`, gives `cdi`
  };
}
