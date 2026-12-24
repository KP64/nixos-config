{
  den.aspects.kg = { host, ... }: {
    homeManager.programs.delta = {
      enable = !host.isServer;
      enableGitIntegration = true;
      enableJujutsuIntegration = true;
      options.line-numbers = true;
    };
  };
}
