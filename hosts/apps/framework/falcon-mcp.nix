# CrowdStrike Falcon MCP server — github:lcleveland/falcon-mcp. Framework-only
# for the same reason as falcon-sensor.nix: the tenant is work infrastructure.
#
# CLI-only, no systemd service: this is a single-user workstation tool used by
# Claude Code over stdio, not a shared HTTP endpoint. Here `enable` only puts
# the binary on PATH; the service stays off until http.enable is set. Having it
# on the system PATH is what keeps the MCP from failing with ENOENT at session
# start, when ~/.nix-profile is recreated late after boot.
#
# API CLIENT (already set up, in ~/.config/crowdstrike, persisted by itera's
# impermanence list):
#   client-id and client-secret files for an API client (Falcon console:
#   Support and resources -> API clients and keys), read-only scopes.
#
# Register it with Claude Code (bare name, resolved from PATH):
#   claude mcp add falcon -s user -- falcon-mcp --stdio \
#     --client-id-file $HOME/.config/crowdstrike/client-id \
#     --client-secret-file $HOME/.config/crowdstrike/client-secret
#
# Read-only by default (no --allow-* flags passed): the server refuses every
# write until a capability is turned on, e.g.
# services.falcon-mcp.extraArgs = [ "--allow-host-tags" ];
{ falcon-mcp, ... }:
{
  imports = [ falcon-mcp.nixosModules.default ];

  services.falcon-mcp.enable = true;
}
