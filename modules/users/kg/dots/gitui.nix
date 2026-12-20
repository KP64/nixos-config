{
  den.aspects.kg.homeManager = { config, ... }: {
    programs.gitui = {
      inherit (config.programs.git) enable;
      keyConfig = # ron
        ''
          (
              open_help: Some(( code: F(1), modifiers: "")),
              move_left: Some(( code: Char('h'), modifiers: "")),
              move_right: Some(( code: Char('l'), modifiers: "")),
              move_up: Some(( code: Char('k'), modifiers: "")),
              move_down: Some(( code: Char('j'), modifiers: "")),
          )
        '';
    };
  };
}
