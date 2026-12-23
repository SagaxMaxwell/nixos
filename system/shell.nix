{
  pkgs,
  ...
}:

{
  programs.nushell.enable = true;
  users.defaultUserShell = pkgs.nushell;
  environment.shells = [ pkgs.nushell ];
}
