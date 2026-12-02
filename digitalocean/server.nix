{
  networking.firewall = {
    allowedTCPPorts = [80 443];
  };

  services.caddy = {
    enable = true;
    virtualHosts = {
      "https://frontend.example.com" = {
        extraConfig = ''
          root * /app/frontend/build
          try_files {path} /index.html
          file_server
        '';
      };
      "https://backend.example.com" = {
        extraConfig = ''
          reverse_proxy :4000
        '';
      };
    };
  };

  services.postgresql = {
    enable = true;
    ensureDatabases = [
      "app"
    ];
    ensureUsers = [
      {
        name = "root";
        ensureClauses.superuser = true;
      }
    ];
  };
}
