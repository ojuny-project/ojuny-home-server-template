{ ... }:

{
  flake.modules.nixos.system-dns-backend =
    { config, lib, ... }:
    let
      cfg = config.ojuny.dns;
      services = lib.filterAttrs (_: service: service.enable && service.dns.enable) config.ojuny.services;
      address = if cfg.address != "" then cfg.address else config.ojuny.network.address;
      proxy = config.ojuny.proxy or { };
      # Extra proxy subdomains resolve to this server, not to their upstream.
      proxyHosts = lib.optionals (proxy.enable or false) (
        map (
          entry: "/${entry.subdomain}.${config.networking.hostName}.${config.ojuny.domain}/${address}"
        ) (lib.filter (entry: entry.subdomain != "") (proxy.extraHosts or [ ]))
      );
      upstreams =
        if config.ojuny.pihole.enable then
          [ "127.0.0.1#${toString config.ojuny.pihole.dnsPort}" ]
        else
          cfg.upstreams;
    in
    {
      options.ojuny.dns = {
        upstreams = lib.mkOption {
          type = lib.types.listOf lib.types.str;
          default = [
            "1.1.1.1"
            "8.8.8.8"
          ];
          description = "Upstream DNS servers.";
        };

        address = lib.mkOption {
          type = lib.types.str;
          default = "";
          description = "Address for generated records. Empty uses ojuny.network.address. Set a static IPv4 on the Network page or override this when using DHCP.";
        };
      };

      config = {
        warnings = lib.optional (
          config.ojuny.network.mode == "dhcp" && cfg.address == ""
        ) "Generated DNS records use ojuny.network.address; in DHCP mode the host address may change. Set a static IPv4 on the Network page or set ojuny.dns.address.";

        services.dnsmasq = {
          enable = true;
          settings = {
            domain-needed = true;
            bogus-priv = true;
            server = upstreams;
            address =
              [ "/${config.networking.hostName}.${config.ojuny.domain}/${address}" ]
              ++ lib.mapAttrsToList (
                _: service: "/${service.hostName}.${config.networking.hostName}.${config.ojuny.domain}/${address}"
              ) services
              ++ proxyHosts;
          };
        };

        networking.firewall = {
          allowedTCPPorts = [ 53 ];
          allowedUDPPorts = [ 53 ];
        };
      };
    };
}
