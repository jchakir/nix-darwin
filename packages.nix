# The one package file: every tool and app is named here, once per way it is
# installed. Data only; it takes `pkgs` (the base) and `fast` (one package
# set per fast-moving group: toolchains, clis, containers, terminal).
#
# Placement rule
#   * no Home Manager module in this repo -> `system`
#   * has a Home Manager module           -> `homeTools` (the user's profile, so root does not get it)
#   * updates often, wanted on its own    -> its group in `fastSystem`, or for a `homeTools` entry
#                                            `programs.<name>.package` in home/programs.nix, from `fast.<group>`
#   * GUI app                             -> `homebrew.casks`
#   * font                                -> `fonts`
#   * CLI tool the Nix cache cannot give  -> `homebrew.brews` (nothing compiled here)
#
# `homebrew.taps` hold strings or { name = "..."; trusted = true; };
# `homebrew.cleanup` is read as "none" when absent.
{ pkgs, fast }:

{
  system = with pkgs; [
    curl
    wget
    zip
    unzip
    superfile
    rtk
    fnm
    zsh-completions
    bandwhich
    duf
    mas
  ];

  # Fast-moving tools with no Home Manager module, one list per `nixpkgs-<group>`
  # input: `nix flake update nixpkgs-<group>` moves only that list.
  # The go, uv, bun, claude-code, neovim, ghostty, zellij and oh-my-posh packages are
  # chosen in home/programs.nix, from the toolchains, clis and terminal groups.
  fastSystem = {
    toolchains = with fast.toolchains; [ pnpm ];
    clis = with fast.clis; [ typst ];
    containers = with fast.containers; [
      podman
      docker-compose
    ];
  };

  fonts = [ pkgs.font-awesome ];

  # Only switches tools on (programs.<name>.enable, in home/default.nix).
  # Their settings go in home/programs.nix or a tool folder under home/.
  homeTools = [
    "direnv"
    "git"
    "ghostty"
    "bat"
    "btop"
    "bun"
    "dircolors"
    "eza"
    "fd"
    "go"
    "ripgrep"
    "uv"
    "fzf"
    "zoxide"
    "zsh"
    "ssh"
    "neovim"
    "zellij"
    "oh-my-posh"
    "claude-code"
  ];

  homebrew = {
    taps = [ ];
    brews = [ ];
    casks = [
      "the-unarchiver"
      "obsidian"
      "brave-browser"
      "spotify"
      "claude"
      "telegram"
      "whatsapp"
      "vorssaint"
      "t3-code"
    ];
    cleanup = "uninstall";
  };
}
