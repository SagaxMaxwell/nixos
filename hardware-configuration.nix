{ modulesPath, ... }:

{
  imports = [
    (modulesPath + "/installer/scan/not-detected.nix")
  ];

  boot.initrd.availableKernelModules = [
    "xhci_pci"
    "nvme"
    "usbhid"
    "usb_storage"
    "sd_mod"
  ];
  boot.kernelModules = [ "kvm-amd" ];

  nixpkgs.hostPlatform = {
    system = "x86_64-linux";
    gcc.arch = "x86-64-v4";
    gcc.tune = "generic";
  };
  hardware.cpu.amd.updateMicrocode = true;
}
