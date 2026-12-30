{ config, pkgs, ... }:

{
  virtualisation = {
    podman = {
      enable = true;
      defaultNetwork.settings.dns_enabled = true;
    };
    containerd = {
      enable = true;
      settings.plugins."io.containerd.grpc.v1.cri".containerd.runtimes.runsc.runtime_type =
        "io.containerd.runsc.v1";
    };
  };

  systemd.services.containerd.path = [ pkgs.gvisor ];

  # Only expose the unprivileged user socket to Docker API clients.
  home-manager.users.maxwell.home.sessionVariables.DOCKER_HOST =
    "unix:///run/user/${toString config.users.users.maxwell.uid}/podman/podman.sock";
  home-manager.users.maxwell.home.packages = [
    pkgs.buildkit
    pkgs.cloud-hypervisor
  ];
}
