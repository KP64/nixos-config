{
  den.aspects.kg.homeManager = { config, ... }: {
    programs.jjui = { inherit (config.programs.jujutsu) enable; };
  };
}
