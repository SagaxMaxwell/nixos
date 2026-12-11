{
  imports = [
    ../hardware-configuration.nix
    (import ./disk.nix { })
    ./persistence.nix
  ];

  system.stateVersion = "26.11";
}
