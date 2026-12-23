# Settings shared by every host (currently just `framework`). itera's opinionated
# defaults are already on (opt-out via mkDefault); this file sets what deviates
# plus the single user. Structure mirrors lcleveland/itera.personal.
#
# Scope decision: only genuinely personal items are ported from eiros. Shell,
# terminal, editor and desktop theme adopt itera's defaults (nushell, wezterm,
# zed, default DMS theme) rather than porting the old eiros customizations.
{ pkgs, lib, config, ... }:
{
  imports = [
    # Apps actually used. GUI apps install per-user; CLI/services in their module.
    ./apps/common/teams.nix
    ./apps/common/zoom.nix
    ./apps/common/yubico.nix
    ./apps/common/onlyoffice.nix
    ./apps/common/cider.nix
    ./apps/common/vesktop.nix
    ./apps/common/caprine.nix
    ./apps/common/vlc.nix
    ./apps/common/uxplay.nix # AirPlay receiver: iPhone screen-cast to this machine (run `airplay`)
    ./apps/common/tailscale.nix # tailnet client for homelab access (DNS untouched)
    ./apps/common/eml-viewer.nix # lightweight .eml viewer (renders to browser)
    ./apps/common/phisher-triage.nix # `phisher` PhishER triage CLI (~/Documents/phisher-triage)
    ./apps/common/exo.nix # `exo` Exchange Online PowerShell (admin device login)
    ./apps/common/graph.nix # `graph` Microsoft Graph PowerShell (admin browser sign-in)
    ./apps/common/dev-tools.nix
    ./apps/common/flake-preflight.nix # `flake-eval` preflight + weekly input check
    ./apps/common/git-eod-push.nix # weekday 4:30 PM push of existing commits (`git-eod-push --dry-run`)
    ./apps/common/watchtower.nix # security dashboard tray icon + server

    # Kept personal automations / tools.
    ./apps/common/teams-music-pause.nix # pause music when Teams grabs the mic
    ./apps/common/keybinds-cheatsheet.nix # Super+F1 keybind/alias popup
    ./apps/common/personal-commands.nix # fixhdmi, claude, freshworks, deploy, rebuild
    ./apps/common/mango-keybinds.nix # personal mango keybinds (hardware-agnostic)
    ./apps/common/wezterm.nix # force OpenGL front-end (WebGpu crashes 2nd window on amdgpu)
    ./apps/common/wallpaper.nix # Astros wallpaper + lock/greeter wallpaper paths
    ./apps/common/thumb-buttons-tuios.nix # LIFT thumb buttons = prev/next tuios window while tuios has focus
  ];

  # Git identity. No upstream itera battery for this yet, so write ~/.gitconfig
  # directly through hjem — it is re-linked every boot, so it needs NO
  # impermanence persistence.
  hjem.users.vwestberg.files.".gitconfig".text = ''
    [user]
    	name = Vincent Westberg
    	email = vwestberg@lselectric.com
  '';

  # GTK: consume DMS's generated palette. DMS's internal matugen writes
  # ~/.config/gtk-{3.0,4.0}/dank-colors.css (32 @define-color entries) on every
  # theme change, but nothing imported it, so GTK apps were themed only by the
  # `GTK_THEME=Adwaita:dark` env var itera sets in desktop/theme.nix — i.e. they
  # ignored the palette entirely. These two one-line stylesheets are the missing
  # consumer. Adwaita stays the theme; the import just re-points its named
  # colors at the Astros palette. There is no upstream itera option for gtk.css,
  # hence hjem directly (same as .gitconfig above, re-linked every boot so it
  # needs no impermanence entry).
  hjem.users.vwestberg.files = {
    ".config/gtk-3.0/gtk.css".text = ''
      @import url("dank-colors.css");
    '';
    ".config/gtk-4.0/gtk.css".text = ''
      @import url("dank-colors.css");
    '';
  };

  # NinjaOne remote session player: installs ncplayer + registers the ninjarmm://
  # URL handler. Replaces the old impure ~/private/*.deb + --impure workflow.
  programs.ninjarmm-ncplayer.enable = true;

  # Claude desktop app: Chat, Cowork, and Claude Code in one window. Cowork's VM
  # sandbox needs /dev/kvm; the module adds listed users to the kvm group and
  # wires the OVMF/virtiofsd/vhost_vsock pieces the app's Linux build hardcodes.
  # First login after a rebuild needs a logout/login (kvm group) — see
  # https://github.com/nmcbride/claude-desktop-nix for the manual-test path if
  # Cowork still says unsupported after that.
  programs.claude-desktop = {
    enable = true;
    cowork.kvmUsers = [ "vwestberg" ];
  };

  # Bluetooth TRIAL (2026-12-11): the Logitech LIFT (BLE mouse) sometimes shows up
  # but never finishes connecting. bluetoothd logged HOG "Request attribute has
  # encountered an unlikely error" reads on 2026-12-10, the link-not-encrypted-yet
  # pattern. Privacy off: itera defaults host address privacy to network/on, a
  # known cause of flaky LE HID reconnects. FastConnectable: quicker HID
  # reconnects, a little more power. JustWorksRepairing: re-pair without a
  # confirm prompt. These apply to every Bluetooth device (also the JBL
  # headphones). Revert by deleting this block; keep it only if the mouse stops
  # failing to connect.
  hardware.bluetooth.settings.General = {
    Privacy = lib.mkForce "off";
    FastConnectable = true;
    JustWorksRepairing = "always";
  };

  # Allow vesktop's pinned electron (see apps/common/vesktop.nix note).
  nixpkgs.config.permittedInsecurePackages = [ "electron-40.10.5" ];

  # NOTE: nothing here configures screen sharing, deliberately. It has TWO halves
  # and both are upstream itera defaults now:
  #
  #   1. NIXOS_OZONE_WL — set by desktop/mango.nix as `mkDefault "1"`. It is what
  #      makes teams-for-linux's wrapper emit --ozone-platform-hint=auto and
  #      --enable-features=...,WebRTCPipeWireCapturer. Without it Teams runs under
  #      XWayland and the share button silently does nothing.
  #   2. xdg-desktop-portal-wlr's source picker — desktop/screencast.nix sets
  #      `chooser_cmd` to the DMS launcher plugin (`#share` trigger). Without it
  #      xdpw falls back to a bare slurp crosshair, then six dmenu programs itera
  #      does not ship, then "[ERROR] wlroots: no output found" — and with more
  #      than one output there is no auto-pick fallback at all, so every request
  #      dies. It is also what makes single-WINDOW sharing possible, not just a
  #      whole monitor, which matters on the 5120-wide ultrawide.
  #
  # If screen sharing breaks again, check BOTH before writing anything here. The
  # live picker config is a store path on the xdpw unit's --config= flag, NOT
  # /etc/xdg/xdg-desktop-portal-wlr/config (that path does not exist).

  # Recurring "DNS down" fix (memory: DNS/DNSSEC). systemd-resolved was rejecting
  # unsigned answers; disable DNSSEC validation. (New option path; the old
  # services.resolved.dnssec was renamed.)
  services.resolved.settings.Resolve.DNSSEC = "false";

  itera = {
    # Claude Code CLI, system-wide + ~/.claude / ~/.claude.json state persisted
    # across the wiped root. Also wires Claude into itera's default Zed editor.
    ai.claude.enable = true;

    # Pin the NixOS release the stateful data matches. Set ONCE at install time.
    nix.stateVersion = "25.11";

    # The `itera` command's rebuild/update verbs build from this flake. Point it
    # at the GitHub remote so rebuilds need no checkout on disk.
    # CHANGE if the repo lands somewhere other than 4thehalibit.
    update.flake = "github:4thehalibit/itera.users.personal";

    hardware.cpu = "amd";

    # Desktop: mango (dwl/wlroots) + DankMaterialShell. mango is opt-in.
    desktop.mango.enable = true;

    # File manager: nautilus, not itera's nemo default. Swapping the PACKAGE
    # rather than disabling the battery and installing nautilus separately keeps
    # everything else the battery wires up — gvfs (network/trash/mounts),
    # tumbler (thumbnails) and dconf — which nautilus wants just as much as nemo
    # does. The mime handler below is the battery's other half; it hardcodes
    # nemo.desktop as a mkDefault, so without the override a double-clicked
    # folder would still open the file manager that is no longer installed.
    desktop.fileManager.package = pkgs.nautilus;

    # Auto idle: lock after 8 minutes, suspend after 10 (DMS owns idle/lock/
    # suspend via ~/.config/DankMaterialShell/settings.json; timeouts are in
    # SECONDS, 0 = never). Same on AC and battery. lockBeforeSuspend also locks
    # on any suspend path. DMS respects idle-inhibitors, so a Teams/Zoom call or
    # video playback keeps it awake. Adjust the seconds to change the timeouts.
    programs.dankMaterialShell.settings = {
      # Palette: Houston Astros (modern era) — navy #002D62 + orange #EB6E1F.
      # DMS otherwise falls back to its stock `purple` theme, which is what this
      # replaces. A custom theme is two keys plus one JSON file (DMS
      # Common/Theme.qml switchTheme -> loadCustomThemeFromFile); loading it also
      # runs buildMatugenColorsFromTheme, so DMS's internal matugen regenerates
      # ~/.config/{mango/dms,wezterm/colors,gtk-*,zed/themes}/ from these colors.
      # Of those only the GTK CSS and the Zed theme are actually consumed (see
      # the gtk.css written below and the zed theme override further down) —
      # mango and wezterm get explicit values in their own files instead, since
      # the mango template emits only 3 of its 11 colors and the wezterm one
      # derives its ANSI ramp from Material tones rather than a tuned 16.
      #
      # NOTE ~/.config/DankMaterialShell/settings.json is a read-only nix store
      # symlink, and DMS detects that and refuses to persist — so the in-shell
      # theme picker and `dms ipc call settings set` will NOT stick. Nix is the
      # only working lever. Colors live in the JSON, not here.
      currentThemeName = "custom";
      customThemeFile = "${./apps/common/astros-theme.json}";

      acLockTimeout = 480;
      batteryLockTimeout = 480;
      acSuspendTimeout = 600;
      batterySuspendTimeout = 600;
      lockBeforeSuspend = true;

      # Bar layout. itera ships this list as an mkDefault, and it is one whole
      # value rather than a merged attrset, so changing a single widget means
      # restating the whole thing here.
      #
      # TWO BARS, SPLIT BY SCREEN. The three panels this laptop sees differ in
      # LOGICAL width by 3.2x, because each runs a different scale:
      #
      #   eDP-1   2560x1600 @ 1.6  ->  1600   (laptop, and often the only screen)
      #   DP-4    3840x2160 @ 1.5  ->  2560   (home 4K)
      #   DP-11   5120x1440 @ 1.0  ->  5120   (work 49" ultrawide)
      #
      # One `screenPreferences = ["all"]` bar therefore put the same 16 widgets
      # on a 1600px panel and a 5120px one. The laptop bar below drops what is
      # reachable another way; the desktop bar keeps everything.
      #
      # GROUPING: DMS has NO collapsible widget group for bars (checked the
      # source: nothing group-shaped in Modules/DankBar, and desktopWidgetGroups
      # is for desktop widgets). What it does have is `separator`, a 1px
      # hairline widget id. So the right side is split into clusters by WHY you
      # look at them, in the same order on both bars so muscle memory carries
      # over between docked and undocked:
      #
      #   where am I | machine load | wants attention | controls
      #
      # WHAT WAS DROPPED FROM THE LAPTOP BAR AND WHERE IT WENT:
      #   clipboard      already on SUPER+V (see apps/common/mango-keybinds.nix)
      #   cpuUsage       SUPER+I -> `dms ipc call processlist toggle`, and the
      #   memUsage       dash overview tab has a SystemMonitorCard with both
      #   weather        the dash has a whole weather tab
      # `music` stays on both: DMS does not even load that widget without an
      # active MPRIS player, so it costs nothing when nothing is playing.
      #
      # TWO TRAPS, both load-bearing:
      #   showOnLastDisplay on the DESKTOP bar must stay false. When true, DMS
      #   shows a bar whose screenPreferences match NOTHING as long as exactly
      #   one screen is connected — so the full bar would come back on the
      #   laptop the moment it is undocked, undoing the entire split.
      #
      #   controlCenterButton has to stay on at least one bar. `dms ipc call
      #   control-center open|toggle` resolves through
      #   getPreferredBar("controlCenterButtonRef") and returns null when no bar
      #   carries that widget, so dropping it everywhere breaks the IPC.
      #
      # Widget entries may be strings OR attrsets with per-widget options (DMS
      # DankBar.qml does Object.assign, so any key passes through to the
      # widget). Only the ones that need an option are written as attrsets.
      #
      #   caffeine       click-to-toggle idle inhibitor — the timeouts above
      #                  suspend mid-presentation otherwise. DMS honours
      #                  idle-inhibitors from Teams/Zoom automatically, but a
      #                  slide deck in a browser tab does not take one, which is
      #                  exactly the case this covers. Replaces DMS's built-in
      #                  `idleInhibitor` purely for the icon (see the plugin dir
      #                  registered below); the toggle underneath is the same
      #                  SessionService call, so this pill, the Control Center
      #                  tile and `dms ipc call inhibit toggle` stay in sync.
      #   iteraUpdate    itera's own update pill (desktop/update-indicator.nix).
      #                  READ-ONLY and itera-only: it compares the itera rev this
      #                  system was built from against the repository head and
      #                  prints the command. It never bumps a lock, pushes, or
      #                  rebuilds, and it does not watch nixpkgs or the other
      #                  inputs in this flake's lock. Costs an unauthenticated
      #                  github.com poll every 30 min (pollIntervalSeconds).
      barConfigs = [
        # Laptop panel: 1600 logical px. Keep `id = "default"` — DMS refuses to
        # delete the bar with that id, so it is the one that must always exist.
        {
          id = "default";
          name = "Laptop Bar";
          enabled = true;
          position = 0;
          screenPreferences = [ "eDP-1" ];
          # True here on purpose: this is the bar that SHOULD appear if the
          # connector name ever fails to match.
          showOnLastDisplay = true;
          # 2 instead of the default 4 — 7 pills on 1600px want the room.
          spacing = 2;
          leftWidgets = [
            "launcherButton"
            "workspaceSwitcher"
            # mango layout picker (itera's default has it; restating barConfigs dropped it).
            "layout"
            # Smallest variant, no title text: the window title is the single
            # most elastic thing on the bar and it is already in the overview.
            {
              id = "focusedWindow";
              focusedWindowCompactMode = true;
              focusedWindowSize = 0;
            }
          ];
          centerWidgets = [
            "music"
            { id = "clock"; clockCompactMode = true; }
          ];
          rightWidgets = [
            # where am I
            "ipIndicator"
            "tailscale"
            # Hard cap at 3. DMS's auto-overflow otherwise allows up to ~50% of
            # the section width (clamped 2-10), so on this panel the tray would
            # grow to roughly 8 icons before hiding any. Anything past the third
            # goes behind the tray's own chevron instead of lengthening the bar.
            { id = "systemTray"; trayMaxVisibleItems = 3; }
            "separator"
            # wants attention
            "iteraUpdate"
            "notificationButton"
            "separator"
            # controls
          ]
          ++ lib.optionals (config.services ? netskope) [ "netskope" ]
          ++ [
            "caffeine"
            # Icon only on AC, number when it actually matters.
            { id = "battery"; showBatteryPercentOnlyOnBattery = true; }
            "controlCenterButton"
          ];
        }

        # Home 4K (2560 logical) and work 49" ultrawide (5120 logical). Same
        # cluster order as above, plus the machine-load cluster.
        {
          id = "desktop";
          name = "Desktop Bar";
          enabled = true;
          position = 0;
          screenPreferences = [
            "VX3211-4K"
            "XG49DH16C"
          ];
          # MUST be false — see the trap note above. True would put this bar
          # back on the laptop whenever the laptop is the only screen.
          showOnLastDisplay = false;
          leftWidgets = [
            "launcherButton"
            "workspaceSwitcher"
            # mango layout picker (itera's default has it; restating barConfigs dropped it).
            "layout"
            "focusedWindow"
          ];
          centerWidgets = [
            "music"
            "clock"
            "weather"
          ];
          rightWidgets = [
            # where am I
            "ipIndicator"
            "tailscale"
            "systemTray"
            "separator"
            # machine load — minimumWidth = false drops the invisible "100%"
            # placeholder each of these reserves, so they take only the width
            # of the number actually showing.
            { id = "cpuUsage"; minimumWidth = false; }
            { id = "memUsage"; minimumWidth = false; }
            "separator"
            # wants attention
            "iteraUpdate"
            "notificationButton"
            "separator"
            # controls
          ]
          ++ lib.optionals (config.services ? netskope) [ "netskope" ]
          ++ [
            "caffeine"
            "battery"
            "controlCenterButton"
          ];
        }
      ];
    };

    # Coffee-cup idle inhibitor referenced by barConfigs above. Attr name must
    # match the `id` in its plugin.json — DMS looks the enabled flag up by
    # manifest id.
    programs.dankMaterialShell.plugins.caffeine.src = ./apps/common/dms-caffeine;

    # Click-to-toggle Tailscale pill (apps/common/tailscale.nix is the service).
    # Same id rule as caffeine: the attr name must match plugin.json's `id`.
    programs.dankMaterialShell.plugins.tailscale.src = ./apps/common/dms-tailscale;

    # Netskope plugin registration itself lives in apps/framework/netskope.nix,
    # not here: writing plugins.netskope.src in this shared file — even behind
    # mkIf — still creates the "netskope" key in that attrsOf submodule on
    # EVERY host, since mkIf only makes the leaf value conditional, not the
    # key's existence. generic/personal don't import netskope.nix and choked
    # on the resulting valueless submodule. The "netskope" widget id above is
    # a plain string with no such cost: DMS just skips an unregistered id.

    # NOTE: do NOT list a directory here that itera already persists by default
    # (.config/.local/.cache/.ssh/.claude/Documents/Downloads/Pictures).
    # environment.persistence asserts on duplicate directories, so a duplicate
    # fails the build outright — Pictures was adopted upstream 2026-08-19
    # (core/impermanence.nix) and had to be dropped from here for that reason.

    users.vwestberg = {
      description = "Vincent Westberg";
      extraGroups = [
        "wheel"
        "networkmanager"
        "libvirtd"
        "docker"
        "input"
        "dialout" # LED-matrix serial + kbd backlight (framework)
      ];
      # First-boot password (defaults to the username otherwise). CHANGE after
      # first login with `passwd`. A secrets-managed password can be added later
      # (agenix + users.users.vwestberg.hashedPasswordFile).
      initialPassword = "changeme";
      # GUI apps are installed per-app under ./apps/common/*.nix via
      # `itera.users.vwestberg.packages`, matching itera.personal's idiom.

      # Editor palette. itera pins Zed to its built-in One Dark/One Light
      # (mkDefault, modules/programs/zed.nix), while DMS's matugen has been
      # generating ~/.config/zed/themes/dank-zed-theme.json from the live
      # palette all along with nothing selecting it. Point Zed at that instead
      # so it follows the Astros theme. `settings` merges SHALLOW per key
      # (system // per-user), so the whole `theme` attrset has to be restated,
      # not just the one field. Theme names come from the generated file's
      # `themes[].name`, NOT the filename.
      programs.zed.settings.theme = {
        mode = "dark";
        dark = "DankShell Dark";
        light = "DankShell Light";
      };
    };
  };

  # itera.users.vwestberg.extraGroups above does NOT reach real group
  # membership (confirmed via the built users-groups.json: wheel/
  # networkmanager/docker/input/dialout all came back with no vwestberg
  # member, despite description/initialPassword from that same block landing
  # fine). Declare the real option directly too — extraGroups is additive
  # (list-merged), so this does not conflict with itera's block.
  users.users.vwestberg.extraGroups = [
    "wheel"
    "networkmanager"
    "libvirtd"
    "docker"
    "input"
    "dialout" # LED-matrix serial + kbd backlight (framework)
  ];

  # nixos-rebuild without a password prompt (eiros applications/sudo.nix).
  security.sudo.extraRules = [
    {
      users = [ "vwestberg" ];
      commands = [
        {
          command = "/run/current-system/sw/bin/nixos-rebuild";
          options = [ "NOPASSWD" ];
        }
      ];
    }
  ];

  # Other half of the nautilus swap above (itera's file-manager battery sets
  # this to "nemo.desktop" with mkDefault).
  xdg.mime.defaultApplications."inode/directory" = "nautilus.desktop";
}
