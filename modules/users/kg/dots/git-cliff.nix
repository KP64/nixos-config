{
  den.aspects.kg.homeManager = { config, ... }: {
    programs.git-cliff = { inherit (config.programs.git) enable; };
  };
}
