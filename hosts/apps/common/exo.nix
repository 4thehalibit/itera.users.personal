# exo: Exchange Online PowerShell.
#   exo                      app-only session (cert), stays open
#   exo 'Get-Mailbox bob'    run one command, then exit
#   exo -a [command]         same, but as an admin via interactive browser sign-in
# Default is the app-only path: AppId in ~/.config/exchange/app-id, cert.pfx and
# pfx-password beside it. It covers mailbox permissions and reads; anything the
# app's role cannot do (transport rules) needs -a. Device-code login is not used
# because Conditional Access blocks it (AADSTS53003), hence the browser sign-in.
# ExchangeOnlineManagement installs to ~/.local/share/powershell/Modules, which
# itera persists by default (.local), so the install happens once.
{ pkgs, ... }:
let
  exo = pkgs.writeShellScriptBin "exo" ''
    mode=app
    if [ "''${1:-}" = "-a" ]; then mode=admin; shift; fi
    if [ "$mode" = admin ]; then
      connect='Connect-ExchangeOnline -ShowBanner:$false'
    else
      # Absolute paths on purpose: "~" fails with "Certificate is not accessible".
      connect='
        $d = "$env:HOME/.config/exchange"
        $pw = ConvertTo-SecureString -String (Get-Content -Raw "$d/pfx-password").Trim() -AsPlainText -Force
        Connect-ExchangeOnline -AppId (Get-Content -Raw "$d/app-id").Trim() -CertificateFilePath "$d/cert.pfx" -CertificatePassword $pw -Organization lselectric.com -ShowBanner:$false
      '
    fi
    init="
      if (-not (Get-Module -ListAvailable ExchangeOnlineManagement)) {
        Install-Module ExchangeOnlineManagement -Scope CurrentUser -Force
      }
      $connect
    "
    if [ $# -eq 0 ]; then
      exec ${pkgs.powershell}/bin/pwsh -NoProfile -NoExit -Command "$init"
    else
      exec ${pkgs.powershell}/bin/pwsh -NoProfile -Command "$init; $*; Disconnect-ExchangeOnline -Confirm:\$false"
    fi
  '';
in
{
  environment.systemPackages = [ exo ];
}
