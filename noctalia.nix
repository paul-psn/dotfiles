{ pkgs, inputs, ... }:
{
  
  home-manager.users.paul = {
    # import the home manager module
    imports = [
      inputs.noctalia.homeModules.default
    ];


    # configure options
    programs.noctalia = {
      enable = true;
    };
  };
}
