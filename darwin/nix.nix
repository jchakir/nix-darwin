{ ... }:

{
  nix.settings.experimental-features = "nix-command flakes";

  # Weekly. Rollback reaches back 30 days; the current generation always stays.
  nix.gc = {
    automatic = true;
    options = "--delete-older-than 30d";
  };
}
