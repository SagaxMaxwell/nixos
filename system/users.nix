{
  users.users.maxwell = {
    isNormalUser = true;
    description = "Maxwell";
    extraGroups = [
      "networkmanager"
      "wheel"
    ];
  };

  users.groups.nixbuilder = {};

  users.users.nixbuilder = {
    isSystemUser = true;
    group = "nixbuilder";
    useDefaultShell = true;
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIG+WIsoY+URRxjLVThq25z/g8DBwaAWLqwSSmffxemLE"
    ];
  };

  security = {
    sudo.enable = false;
    run0 = {
      enable = true;
      sudo-shim.enable = true;
    };
  };
}
