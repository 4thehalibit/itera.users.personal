# graph: Microsoft Graph PowerShell, signed in as an admin through the browser.
#   graph                       interactive session, stays open
#   graph 'Get-MgUser -UserId bob@example.com'    run one command, then exit
#   graph -s 'User.ReadWrite.All,Group.ReadWrite.All' [command]    pick the scopes
# Default scope is User.ReadWrite.All. Interactive browser sign-in on purpose:
# Conditional Access blocks device-code login (AADSTS53003). Only the
# Authentication and Users modules are installed, the full Microsoft.Graph set is
# huge. Install another module by hand when a command needs it. Modules land in
# ~/.local/share/powershell/Modules, which itera persists, so this happens once.
{ pkgs, ... }:
let
  graph = pkgs.writeShellScriptBin "graph" ''
    scopes=User.ReadWrite.All
    if [ "''${1:-}" = "-s" ]; then scopes="$2"; shift 2; fi
    init="
      if (-not (Get-Module -ListAvailable Microsoft.Graph.Users)) {
        Install-Module Microsoft.Graph.Authentication, Microsoft.Graph.Users -Scope CurrentUser -Force
      }
      Connect-MgGraph -Scopes '$scopes' -NoWelcome
    "
    if [ $# -eq 0 ]; then
      exec ${pkgs.powershell}/bin/pwsh -NoProfile -NoExit -Command "$init"
    else
      exec ${pkgs.powershell}/bin/pwsh -NoProfile -Command "$init; $*; Disconnect-MgGraph | Out-Null"
    fi
  '';
in
{
  environment.systemPackages = [ graph ];
}
