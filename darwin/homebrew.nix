{
  inputs,
  pkgs,
  fast,
  userConfig,
  packagesFile,
  ...
}:

let
  packages = import packagesFile { inherit pkgs fast; };
  brew = packages.homebrew;
in
{
  imports = [ inputs.nix-homebrew.darwinModules.nix-homebrew ];

  nix-homebrew = {
    enable = true;
    user = userConfig.user;
    autoMigrate = true;
    extraEnv.HOMEBREW_NO_ANALYTICS = "1";
  };

  # Taps, brews, casks and the cleanup mode come from packages.nix.
  homebrew = {
    enable = true;
    taps = brew.taps or [ ];
    brews = brew.brews or [ ];
    casks = brew.casks or [ ];
    onActivation.cleanup = brew.cleanup or "none";
  };
}
