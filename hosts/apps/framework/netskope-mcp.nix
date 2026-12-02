# Netskope MCP server — github:lcleveland/netskope-mcp. Framework-only for the
# same reason as netskope.nix: the tenant is work infrastructure.
#
# CLI-only, no systemd service: this is a single-user workstation tool used by
# Claude Code over stdio, not a shared HTTP endpoint, so `enable` (the daemon)
# stays off and only the binary goes on PATH. Having it on the system PATH is
# what keeps the MCP from failing to connect at session start.
#
# Tenant: lselectric.goskope.com. The REST API v2 token is read from
# ~/.config/netskope/token (persisted by itera's impermanence list).
#
# Register it with Claude Code (bare name, resolved from PATH):
#   claude mcp add netskope -s user -- netskope-mcp --stdio \
#     --tenant lselectric --api-token-file $HOME/.config/netskope/token
{ netskope-mcp, ... }:
{
  imports = [ netskope-mcp.nixosModules.default ];

  services.netskope-mcp.installCli = true;
}
