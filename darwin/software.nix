{
  lib,
  pkgs,
  fast,
  packagesFile,
  ...
}:

let
  packages = import packagesFile { inherit pkgs fast; };
in
{
  nixpkgs.config.allowUnfree = true;

  environment.systemPackages =
    packages.system ++ lib.concatLists (lib.attrValues packages.fastSystem);
  fonts.packages = packages.fonts;
}
