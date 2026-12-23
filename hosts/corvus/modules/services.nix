{ config, ... }:

let
  tailnet = "trex-alpheratz.ts.net";
  serve = "${config.services.tailscale.package}/bin/tailscale serve";
  vaultwardenPort = toString config.services.vaultwarden.config.ROCKET_PORT;
  beszelPort = toString config.services.beszel.hub.port;
in
{
  # В CLI можно независимо задать HTTPS для клиентов и HTTP для локальных приложений.
  systemd.services.tailscale-web-services = {
    description = "Publish Vaultwarden and Beszel via Tailscale Services";
    wantedBy = [ "multi-user.target" ];
    wants = [ "tailscaled.service" ];
    after = [ "tailscaled.service" ];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
      Restart = "on-failure";
      RestartSec = "15s";
      ExecStart = [
        "${serve} --service=svc:vaultwarden --https=443 http://127.0.0.1:${vaultwardenPort}"
        "${serve} --service=svc:beszel --https=443 http://127.0.0.1:${beszelPort}"
      ];
      ExecStop = [
        "${serve} --service=svc:vaultwarden --https=443 off"
        "${serve} --service=svc:beszel --https=443 off"
      ];
    };
  };

  # Бан за перебор паролей на странице входа в vaultwarden
  environment.etc."fail2ban/filter.d/vaultwarden.conf".text = ''
    [Definition]
    failregex = ^.*\[vaultwarden::api::identity\]\[ERROR\] Username or password is incorrect\..*IP: <ADDR>\.
    ignoreregex =
  '';

  services = {
    tailscale.enable = true;

    openssh = {
      enable = true;
    };

    fail2ban = {
      enable = true;
      maxretry = 5;
      bantime = "1h";
      jails = {
        # Бан за перебор паролей на странице входа в vaultwarden
        vaultwarden = {
          settings = {
            enabled = true;
            port = "http,https";
            filter = "vaultwarden";
            backend = "systemd";
            journalmatch = "_SYSTEMD_UNIT=vaultwarden.service";
          };
        };
      };
    };

    beszel = {
      hub = {
        enable = true;
        host = "127.0.0.1";
        port = 8090;
        environment.APP_URL = "https://beszel.${tailnet}";
      };
      agent = {
        enable = true;
        environment = {
          KEY = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIHOaZwkyoUgXRr+UZg80fODDRuFBdhM3VpXGhhbWtIg+";
        };
      };
    };

    vaultwarden = {
      enable = true;
      config = {
        DOMAIN = "https://vaultwarden.${tailnet}";
        IP_HEADER = "X-Forwarded-For";
        SIGNUPS_ALLOWED = false;
        ROCKET_ADDRESS = "127.0.0.1";
        ROCKET_PORT = 8222;
      };
      backupDir = "/mnt/backup/vaultwarden";
    };
  };
}
