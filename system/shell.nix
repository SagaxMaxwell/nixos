{ config, ... }:

{
  programs.nushell.enable = true;
  users.defaultUserShell = config.programs.nushell.package;
  environment.shells = [ config.programs.nushell.package ];
}
