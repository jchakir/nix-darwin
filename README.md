# nix-darwin

A Nix flake that configures one Apple Silicon Mac with
[nix-darwin](https://github.com/nix-darwin/nix-darwin) (system settings,
Homebrew through `nix-homebrew`) and
[Home Manager](https://github.com/nix-community/home-manager) (shell and tools).
It is built for the author's machine; the repo is public but not meant to be
forked.

## Layout

```text
flake.nix          inputs; constants `system` and `repoPath`; builds the one host
user-config.nix    the author's values: user, host, full name, Git identity, SSH key names
packages.nix       THE package file: every tool and app is named here (see Placement rule)
darwin/            system side (nix-darwin)
home/              user side (Home Manager)
```

`flake.nix` builds `darwinConfigurations.<hostname>` from `./darwin` and passes
`inputs`, `self`, `userConfig`, `system`, `repoPath`, `fast` and `packagesFile` to the
system modules and, through `extraSpecialArgs`, to Home Manager. No file is
named after the host.

Values that sit outside `user-config.nix`, on purpose: `system`
(`aarch64-darwin`) and `repoPath` (the home directory plus `/nix-darwin`) in
`flake.nix`, and the `~/.ssh/` prefix in `home/ssh` and `home/programs.nix`. The
checkout must live at `~/nix-darwin`: `repoPath` feeds the Neovim link, and the
`zshrc` alias finds the repo through that link.

## Rebuild

Build without switching (writes nothing into the repo; never run
`darwin-rebuild build` here, it creates `./result`):

```bash
nix build --no-link .#darwinConfigurations.<hostname>.system
```

Switch, from Terminal.app (not from Ghostty or a zellij pane, because a switch
that touches Ghostty can end the session that runs it):

```bash
sudo darwin-rebuild switch --flake ~/nix-darwin#<hostname>
```

`<hostname>` is `hostname` in `user-config.nix`. Flakes only see files that git
tracks: `git add -N <new file>` before building.

`nix fmt` formats the Nix files. On every push, GitHub Actions checks the
formatting and that the configuration evaluates (it does not build it).

Garbage collection runs weekly and deletes system generations older than 30 days,
so that is how far back a rollback can go.

## Package sources

`nixpkgs` is the base (nixpkgs-unstable): everything not in a group below. Tools that
release often come from their own nixpkgs-unstable input, one per group, so one
group updates without moving the rest:

| Input | Packages | Update |
|---|---|---|
| `nixpkgs` | everything else | `nix flake update nixpkgs` |
| `nixpkgs-toolchains` | go, uv, bun, pnpm | `nix flake update nixpkgs-toolchains` |
| `nixpkgs-clis` | typst, claude-code | `nix flake update nixpkgs-clis` |
| `nixpkgs-containers` | podman, docker-compose | `nix flake update nixpkgs-containers` |
| `nixpkgs-terminal` | ghostty-bin, neovim, zellij, oh-my-posh | `nix flake update nixpkgs-terminal` |

A bare `nix flake update` moves every input, so name the one you want. The groups
are the `fast` attribute set in `flake.nix`; `packages.nix` lists the system
packages of each group (`fastSystem`) and `home/programs.nix` sets the package of
each Home Manager tool.

## Placement rule

Written at the top of [packages.nix](packages.nix):

- a tool with no Home Manager module in this repo goes to `system`;
- a tool that has a Home Manager module goes to `homeTools` (switched on as
  `programs.<name>.enable`; settings stay in `home/programs.nix` and `home/<tool>/`);
- a tool that updates often goes to its group: `fastSystem` for `system` tools,
  `programs.<name>.package = fast.<group>.<pkg>` in `home/programs.nix` for `homeTools`;
- a GUI app goes to `homebrew.casks`;
- a font goes to `fonts`;
- a command-line tool that cannot be substituted from the Nix cache goes to
  `homebrew.brews`, so nothing is compiled on the machine.

## Author-only steps

Agents build and compare; they never switch, push or uninstall. These are done
by hand:

1. Check Guest login: `defaults read /Library/Preferences/com.apple.loginwindow GuestEnabled`
   prints `0`.
2. `homebrew.cleanup` is `"uninstall"`: a formula, cask or tap that
   `packages.nix` does not declare is removed on the next switch, so declare it
   there first.
3. A switch never upgrades casks. Most apps update themselves; for the rest run
   `brew upgrade --cask --greedy`.
4. Commits are signed with the key named by `ssh.github` in `user-config.nix`.
   After a restart, load it with `ssh-add ~/.ssh/<key>`; until then, commits made
   without a terminal (agents, GUI apps) fail.
