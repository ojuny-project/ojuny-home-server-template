/*
  @menu
  displayname = "Reverse proxy";
  icon = "network-workgroup-symbolic";
  order = 50;
  description = "Caddy virtual hosts for enabled services and additional subdomains";
  category = "05-Network";
*/

{ self, ... }:

{
  flake.modules.nixos.system-proxy =
    { config, ... }:
    {
      imports = [ self.modules.nixos.system-proxy-backend ];

      config = {
        # @option widget = "switch"; label = "Enable reverse proxy"; group = "Proxy"; description = "Run Caddy and generate virtual hosts for enabled services.";
        ojuny.proxy.enable = true;

        # @option widget = "switch"; label = "Public TLS"; group = "TLS"; description = "Serve services with a public FQDN over HTTPS using Caddy automatic TLS.";
        ojuny.proxy.tls = true;

        # @option widget = "text"; label = "ACME email"; group = "TLS"; advanced = true; description = "Email address for ACME certificate registration. Empty uses the Caddy default.";
        ojuny.proxy.acmeEmail = "";

        # @option widget = "switch"; label = "Open firewall"; group = "Proxy"; description = "Open HTTP and HTTPS in the firewall.";
        ojuny.proxy.openFirewall = true;

        # @option widget = "table-list"; label = "Additional subdomains"; columns = [ "subdomain" "ip" "port" ]; columnTypes = [ "str" "str" "str" ]; firstValueEditable = true; addLabel = "Add subdomain"; group = "Additional subdomains"; description = "Proxy <subdomain>.<server-hostname>.<top-level-domain> to http://<ip>:<port>. The record points at this server and is reachable from the LAN only.";
        ojuny.proxy.extraHosts = [ ];
      };
    };
}
