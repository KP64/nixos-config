let
  home = "kg@sindbad";
in
{
  den = {
    homes.x86_64-linux.${home} = { };

    aspects.${home}.homeManager = {
      targets.genericLinux.enable = true;
      programs.home-manager.enable = true;
    };
  };
}
