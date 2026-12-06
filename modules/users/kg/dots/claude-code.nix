{ den, ... }:
{
  den.aspects.kg = {
    includes = [ (den.batteries.unfree [ "claude-code" ]) ];
    homeManager.programs.claude-code.enable = true;
  };
}
