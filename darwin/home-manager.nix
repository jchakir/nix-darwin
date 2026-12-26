{
  inputs,
  userConfig,
  packagesFile,
  repoPath,
  fast,
  ...
}:

{
  imports = [ inputs.home-manager.darwinModules.home-manager ];

  users.users.${userConfig.user} = {
    name = userConfig.user;
    home = userConfig.home;
  };

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    backupFileExtension = "backup";
    extraSpecialArgs = {
      inherit
        inputs
        userConfig
        packagesFile
        repoPath
        fast
        ;
    };
    users.${userConfig.user} = import ../home;
  };
}
