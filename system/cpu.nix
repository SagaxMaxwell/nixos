{
  boot = {
    kernelModules = [
      "kvm-amd"
      "intel_rapl_msr"
    ];
    kernelParams = [ "amd_pstate=active" ];
  };

  hardware.cpu.amd.updateMicrocode = true;
}
