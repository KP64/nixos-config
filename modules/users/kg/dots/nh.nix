{
  den.aspects.kg.homeManager = {
    programs.nh = {
      enable = true;
      clean = {
        enable = true;
        extraArgs = [
          "--keep"
          "5"
          "--keep-since"
          "4d"
        ];
      };
    };
  };
}
