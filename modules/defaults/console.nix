{
  den.default.nixos = { host, ... }: {
    console = {
      enable = !host.isServer;
      useXkbConfig = true;
    };
  };
}
