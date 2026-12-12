{ config, lib, ... }:

{
  services = {
    displayManager.noctalia-greeter = {
      enable = true;
      settings = {
        auth.allow_empty_password = true;
        session.default = "umbriel";
      };
    };

    fprintd = {
      enable = true;
      enablePam = false;
    };
  };

  security.pam.services.greetd = {
    fprintAuth = true;

    # With shadow enabled, greetd delegates authentication to the login stack.
    rules.auth.fprintd = lib.mkIf config.security.shadow.enable {
      order = config.security.pam.services.greetd.rules.auth.login.order - 10;
      control = "sufficient";
      modulePath = "${config.services.fprintd.package}/lib/security/pam_fprintd.so";
    };
  };
}
