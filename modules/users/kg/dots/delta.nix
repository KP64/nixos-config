{
  den.aspects.kg.homeManager = { host, ... }: {
    programs.delta = {
      enable = !host.isServer;
      enableGitIntegration = true;
      enableJujutsuIntegration = true;
      options.line-numbers = true;
    };
  };
}
