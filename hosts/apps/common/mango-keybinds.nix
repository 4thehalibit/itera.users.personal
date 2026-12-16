# Personal mango keybinds, ported from eiros mangowc.nix (Hyprland/Omarchy muscle
# memory: arrow-key focus/swap, Super+Shift app launchers, media cluster, web apps).
#
# WHY WE DISABLE THE ITERA DEFAULTS AND DECLARE THE WHOLE SET:
# itera merges per-user binds over its defaults BY ATTRIBUTE NAME, not by chord
# (effectiveKeybinds = systemKeybinds // userKeybinds). eiros muscle memory relocates
# many chords: focus hjkl -> arrows, close SUPER+q -> SUPER+w, quit SUPER+SHIFT+q ->
# SUPER+CTRL+q, screenshot SUPER+SHIFT+s -> Print, cycleLayout SUPER+SHIFT+n -> launch
# editor, terminal SUPER+t -> SUPER+Return, etc. A surviving default that sits on the
# SAME chord under a DIFFERENT name is NOT displaced by a rename, so it emits a second
# `bind=` line and the chord phantom-fires. Example collisions that would occur if the
# defaults stayed: itera focusleft (SUPER+h) vs our monitor_home (SUPER+h); itera
# closeWindow (SUPER+q) with nothing overriding the NAME; itera notifications is fine
# but cycleLayout (SUPER+SHIFT+n) vs our launch_editor. The purpose-built toggle
# `defaultKeybinds.enable = false` omits systemKeybinds entirely, so effectiveKeybinds =
# these binds ONLY -> exactly one action per chord, no phantoms. (No mkForce needed.)
#
# Field renames vs eiros: modifier_keys->modifierKeys, flag_modifiers->flagModifiers,
# key_symbol->keySymbol, mangowc_command->mangoCommand, command_arguments->commandArguments.
#
# Deviations from the eiros target (intentional itera app adoptions, kept on the eiros
# chords): launch_terminal spawns wezterm (was ghostty) on SUPER+Return; launch_editor
# spawns zeditor/Zed (was code) on SUPER+SHIFT+n. The terminal popup
# (keybinds_cheatsheet) follows the terminal adoption and runs under
# wezterm rather than ghostty so their float windowrules match wezterm's app_id.
{ lib, ... }:
let
  # Tag binds: SUPER+1..9 = view tag, SUPER+SHIFT+1..9 = move window to tag.
  # Generated instead of 18 hand-written lines. move_to_tag uses a KEYCODE match
  # (flagModifiers = [ ]), NOT a keysym match, because SHIFT+digit emits a punctuation
  # keysym (e.g. "exclam") on the US layout, so a keysym match on the digit would never
  # fire. This mirrors itera's own moveToTag default design.
  tagBinds = lib.listToAttrs (lib.concatMap (n:
    let s = toString n; in [
      (lib.nameValuePair "view_tag_${s}" {
        modifierKeys = [ "SUPER" ]; flagModifiers = [ "s" ]; keySymbol = s;
        mangoCommand = "view"; commandArguments = s;
      })
      (lib.nameValuePair "move_to_tag_${s}" {
        modifierKeys = [ "SUPER" "SHIFT" ]; flagModifiers = [ ]; keySymbol = s;
        mangoCommand = "tag"; commandArguments = s;
      })
    ]) (lib.range 1 9));
in
{
  itera.users.vwestberg.programs.mango = {
    # Clean slate: drop all itera default keybinds, declare the full set below.
    defaultKeybinds.enable = false;

    # Default layout: "tile" = auto-sizing master/stack (Hyprland-like — windows
    # fill the screen automatically, no manual column widths). The SUPER+SHIFT+l
    # layout-cycle bind is disabled below. mango layouts:
    # tile, scroller, grid, deck, monocle, center_tile, vertical_tile, vertical_scroller.
    layout = "tile";

    keybinds = tagBinds // {
      # --- focus (arrows instead of hjkl) ------------------------------------
      switch_focus_left         = { modifierKeys = [ "SUPER" ];         flagModifiers = [ "s" ]; keySymbol = "Left";  mangoCommand = "focusdir"; commandArguments = "left"; };
      switch_focus_right        = { modifierKeys = [ "SUPER" ];         flagModifiers = [ "s" ]; keySymbol = "Right"; mangoCommand = "focusdir"; commandArguments = "right"; };
      switch_focus_up           = { modifierKeys = [ "SUPER" ];         flagModifiers = [ "s" ]; keySymbol = "Up";    mangoCommand = "focusdir"; commandArguments = "up"; };
      switch_focus_down         = { modifierKeys = [ "SUPER" ];         flagModifiers = [ "s" ]; keySymbol = "Down";  mangoCommand = "focusdir"; commandArguments = "down"; };

      # --- swap window (arrows) ----------------------------------------------
      swap_window_left          = { modifierKeys = [ "SUPER" "SHIFT" ]; flagModifiers = [ "s" ]; keySymbol = "Left";  mangoCommand = "exchange_client"; commandArguments = "left"; };
      swap_window_right         = { modifierKeys = [ "SUPER" "SHIFT" ]; flagModifiers = [ "s" ]; keySymbol = "Right"; mangoCommand = "exchange_client"; commandArguments = "right"; };
      swap_window_up            = { modifierKeys = [ "SUPER" "SHIFT" ]; flagModifiers = [ "s" ]; keySymbol = "Up";    mangoCommand = "exchange_client"; commandArguments = "up"; };
      swap_window_down          = { modifierKeys = [ "SUPER" "SHIFT" ]; flagModifiers = [ "s" ]; keySymbol = "Down";  mangoCommand = "exchange_client"; commandArguments = "down"; };

      # --- move window to monitor (arrows) -----------------------------------
      move_window_monitor_left  = { modifierKeys = [ "CTRL" "SHIFT" ];  flagModifiers = [ "s" ]; keySymbol = "Left";  mangoCommand = "tagmon"; commandArguments = "left,1"; };
      move_window_monitor_right = { modifierKeys = [ "CTRL" "SHIFT" ];  flagModifiers = [ "s" ]; keySymbol = "Right"; mangoCommand = "tagmon"; commandArguments = "right,1"; };
      move_window_monitor_up    = { modifierKeys = [ "CTRL" "SHIFT" ];  flagModifiers = [ "s" ]; keySymbol = "Up";    mangoCommand = "tagmon"; commandArguments = "up,1"; };
      move_window_monitor_down  = { modifierKeys = [ "CTRL" "SHIFT" ];  flagModifiers = [ "s" ]; keySymbol = "Down";  mangoCommand = "tagmon"; commandArguments = "down,1"; };

      # --- focus monitor (arrows) --------------------------------------------
      focus_monitor_left        = { modifierKeys = [ "SUPER" "ALT" ];   flagModifiers = [ "s" ]; keySymbol = "Left";  mangoCommand = "focusmon"; commandArguments = "left"; };
      focus_monitor_right       = { modifierKeys = [ "SUPER" "ALT" ];   flagModifiers = [ "s" ]; keySymbol = "Right"; mangoCommand = "focusmon"; commandArguments = "right"; };
      focus_monitor_up          = { modifierKeys = [ "SUPER" "ALT" ];   flagModifiers = [ "s" ]; keySymbol = "Up";    mangoCommand = "focusmon"; commandArguments = "up"; };
      focus_monitor_down        = { modifierKeys = [ "SUPER" "ALT" ];   flagModifiers = [ "s" ]; keySymbol = "Down";  mangoCommand = "focusmon"; commandArguments = "down"; };

      # --- scroller layout: column width + stacking (ultrawide ergonomics) ---
      # scroller arranges windows as COLUMNS in a horizontal row; each new window
      # opens as a column to the right (that's your "side by side"). These control
      # a column's WIDTH and let you STACK windows vertically inside one column.
      scroller_width_cycle  = { modifierKeys = [ "SUPER" ];        flagModifiers = [ "s" ]; keySymbol = "c";     mangoCommand = "switch_proportion_preset"; commandArguments = null; };  # cycle focused column width through scroller_proportion_preset
      scroller_width_full   = { modifierKeys = [ "SUPER" "SHIFT" ];flagModifiers = [ "s" ]; keySymbol = "c";     mangoCommand = "set_proportion";           commandArguments = "1.0"; }; # snap focused column to full width, then SUPER+c to shrink back
      scroller_stack_left   = { modifierKeys = [ "SUPER" "CTRL" ]; flagModifiers = [ "s" ]; keySymbol = "Left";  mangoCommand = "scroller_stack";           commandArguments = "left"; };
      scroller_stack_right  = { modifierKeys = [ "SUPER" "CTRL" ]; flagModifiers = [ "s" ]; keySymbol = "Right"; mangoCommand = "scroller_stack";           commandArguments = "right"; };
      scroller_stack_up     = { modifierKeys = [ "SUPER" "CTRL" ]; flagModifiers = [ "s" ]; keySymbol = "Up";    mangoCommand = "scroller_stack";           commandArguments = "up"; };
      scroller_stack_down   = { modifierKeys = [ "SUPER" "CTRL" ]; flagModifiers = [ "s" ]; keySymbol = "Down";  mangoCommand = "scroller_stack";           commandArguments = "down"; };
      # cycle_layout (SUPER+SHIFT+l, switch_layout) DISABLED 2026-10-12: may be unneeded after the update. Restore this line if layout cycling is missed.
      # cycle_layout          = { modifierKeys = [ "SUPER" "SHIFT" ];flagModifiers = [ "s" ]; keySymbol = "l";     mangoCommand = "switch_layout";            commandArguments = null; };

      # --- window / session --------------------------------------------------
      close_window              = { modifierKeys = [ "SUPER" ];         flagModifiers = [ "s" ]; keySymbol = "w";      mangoCommand = "killclient";           commandArguments = null; }; # eiros override q -> w
      quit_mangowc              = { modifierKeys = [ "SUPER" "CTRL" ];  flagModifiers = [ "s" ]; keySymbol = "q";      mangoCommand = "quit";                 commandArguments = null; }; # eiros override SHIFT -> CTRL
      window_toggle_float       = { modifierKeys = [ "SUPER" ];         flagModifiers = [ "s" ]; keySymbol = "g";      mangoCommand = "togglefloating";       commandArguments = null; };
      window_toggle_maximize    = { modifierKeys = [ "SUPER" ];         flagModifiers = [ "s" ]; keySymbol = "m";      mangoCommand = "togglemaximizescreen"; commandArguments = null; };
      window_fullscreen         = { modifierKeys = [ "SUPER" ];         flagModifiers = [ "s" ]; keySymbol = "f";      mangoCommand = "togglemaximizescreen"; commandArguments = null; }; # Omarchy addition (2nd maximize)
      overview_toggle           = { modifierKeys = [ "SUPER" ];         flagModifiers = [ "s" ]; keySymbol = "Tab";    mangoCommand = "toggleoverview";       commandArguments = null; };
      reload_configuration      = { modifierKeys = [ "SUPER" "SHIFT" ]; flagModifiers = [ "s" ]; keySymbol = "r";      mangoCommand = "reload_config";        commandArguments = null; };
      suspend_system            = { modifierKeys = [ "SUPER" "SHIFT" ]; flagModifiers = [ "s" ]; keySymbol = "s";      mangoCommand = "spawn_shell";          commandArguments = "systemctl suspend"; }; # reuses old screenshot chord (screenshot -> Print)

      # --- app launchers -----------------------------------------------------
      launch_terminal           = { modifierKeys = [ "SUPER" ];         flagModifiers = [ "s" ]; keySymbol = "Return"; mangoCommand = "spawn"; commandArguments = "wezterm start"; }; # itera adoption: wezterm (was ghostty)
      launch_browser            = { modifierKeys = [ "SUPER" "SHIFT" ]; flagModifiers = [ "s" ]; keySymbol = "Return"; mangoCommand = "spawn"; commandArguments = "vivaldi"; };
      launch_file_browser       = { modifierKeys = [ "SUPER" "SHIFT" ]; flagModifiers = [ "s" ]; keySymbol = "f";      mangoCommand = "spawn"; commandArguments = "nautilus"; };
      launch_vivaldi            = { modifierKeys = [ "SUPER" "SHIFT" ]; flagModifiers = [ "s" ]; keySymbol = "v";      mangoCommand = "spawn"; commandArguments = "vivaldi"; };
      launch_teams              = { modifierKeys = [ "SUPER" "SHIFT" ]; flagModifiers = [ "s" ]; keySymbol = "t";      mangoCommand = "spawn"; commandArguments = "teams-for-linux"; };
      launch_editor             = { modifierKeys = [ "SUPER" "SHIFT" ]; flagModifiers = [ "s" ]; keySymbol = "n";      mangoCommand = "spawn"; commandArguments = "zeditor"; }; # itera adoption: Zed (was code)
      launch_cider              = { modifierKeys = [ "SUPER" "SHIFT" ]; flagModifiers = [ "s" ]; keySymbol = "m";      mangoCommand = "spawn"; commandArguments = "cider-2"; };

      # --- DMS actions -------------------------------------------------------
      launch_spotlight          = { modifierKeys = [ "SUPER" ];         flagModifiers = [ "s" ]; keySymbol = "d";      mangoCommand = "spawn_shell"; commandArguments = "dms ipc call spotlight toggle"; };
      lock_screen               = { modifierKeys = [ "SUPER" ];         flagModifiers = [ "s" ]; keySymbol = "Escape"; mangoCommand = "spawn_shell"; commandArguments = "dms ipc call lock lock"; };
      notifications             = { modifierKeys = [ "SUPER" ];         flagModifiers = [ "s" ]; keySymbol = "n";      mangoCommand = "spawn_shell"; commandArguments = "dms ipc call notifications toggle"; };
      clipboard_toggle          = { modifierKeys = [ "SUPER" ];         flagModifiers = [ "s" ]; keySymbol = "v";      mangoCommand = "spawn_shell"; commandArguments = "dms ipc call clipboard toggle"; };
      # Replaces the cpuUsage/memUsage bar pills, which were dropped from the
      # laptop bar (see the barConfigs comment in ../../common.nix). Those pills
      # opened this same process-list modal on click; the modal has four tabs
      # (Processes / Performance / Disks / System), so nothing is lost. `i` was
      # the only free mnemonic letter.
      system_monitor            = { modifierKeys = [ "SUPER" ];         flagModifiers = [ "s" ]; keySymbol = "i";      mangoCommand = "spawn_shell"; commandArguments = "dms ipc call processlist toggle"; };
      # paste_clipboard REMOVED (2026-07-22): this globally grabbed CTRL+SHIFT+V
      # and ran `dms cl paste | wtype -`, which RETYPED the clipboard via a virtual
      # keyboard — wtype's keymap mismatched and produced garbage (e.g. random
      # digits/symbols) instead of the real text. Ungrabbing the key lets the
      # focused app paste natively from the real clipboard (which DMS keeps
      # populated): CTRL+SHIFT+V in wezterm, CTRL+V in GUI apps. History picker is
      # still SUPER+V (clipboard_toggle above). See [[project-migration-dropped-deps]].
      open_settings             = { modifierKeys = [ "SUPER" ];         flagModifiers = [ "s" ]; keySymbol = "comma";  mangoCommand = "spawn_shell"; commandArguments = "dms ipc call settings toggle"; };
      night_mode                = { modifierKeys = [ "SUPER" "CTRL" ];  flagModifiers = [ "s" ]; keySymbol = "n";      mangoCommand = "spawn_shell"; commandArguments = "dms ipc call night toggle"; }; # eiros override SHIFT -> CTRL
      screenshot                = { modifierKeys = [ ];                 flagModifiers = [ "s" ]; keySymbol = "Print";  mangoCommand = "spawn_shell"; commandArguments = "dms screenshot -d ~/Pictures/Screenshots"; }; # eiros override SUPER+SHIFT+s -> Print
      wallpaper_carousel_toggle = { modifierKeys = [ "SUPER" ];         flagModifiers = [ "s" ]; keySymbol = "b";      mangoCommand = "spawn_shell"; commandArguments = "dms ipc wallpaperCarousel toggle"; }; # reclaims SUPER+b (browser now on SUPER+SHIFT+Return)

      # --- laptop monitor reposition (home vs office) ------------------------
      monitor_home              = { modifierKeys = [ "SUPER" ];         flagModifiers = [ "s" ]; keySymbol = "h";      mangoCommand = "spawn_shell"; commandArguments = "wlr-randr --output eDP-1 --pos 2560,220"; };
      monitor_office            = { modifierKeys = [ "SUPER" ];         flagModifiers = [ "s" ]; keySymbol = "o";      mangoCommand = "spawn_shell"; commandArguments = "wlr-randr --output eDP-1 --pos 5120,1660"; };

      # --- web apps ----------------------------------------------------------
      webapp_chatgpt            = { modifierKeys = [ "SUPER" "SHIFT" ]; flagModifiers = [ "s" ]; keySymbol = "a";      mangoCommand = "spawn"; commandArguments = "vivaldi --app=https://chatgpt.com"; };
      webapp_email              = { modifierKeys = [ "SUPER" "SHIFT" ]; flagModifiers = [ "s" ]; keySymbol = "e";      mangoCommand = "spawn"; commandArguments = "vivaldi --app=https://outlook.office.com"; };
      webapp_youtube            = { modifierKeys = [ "SUPER" "SHIFT" ]; flagModifiers = [ "s" ]; keySymbol = "y";      mangoCommand = "spawn"; commandArguments = "vivaldi --app=https://youtube.com"; };
      # Ticket Triage board (Claude artifact). SUPER+t was free; SUPER+SHIFT+t is Teams.
      webapp_ticket_triage      = { modifierKeys = [ "SUPER" ];         flagModifiers = [ "s" ]; keySymbol = "t";      mangoCommand = "spawn"; commandArguments = "vivaldi --app=https://claude.ai/artifact/MSgLftH5Ha26feUfYbAzjM"; };
      # Watchtower security dashboard (local server, started by the watchtower user service).
      webapp_watchtower         = { modifierKeys = [ "SUPER" "SHIFT" ]; flagModifiers = [ "s" ]; keySymbol = "w";      mangoCommand = "spawn"; commandArguments = "vivaldi --app=http://127.0.0.1:8787"; };

      # --- popups (launched in wezterm; matched floating via extraConfig) ----
      keybinds_cheatsheet       = { modifierKeys = [ "SUPER" ];         flagModifiers = [ "s" ]; keySymbol = "F1";     mangoCommand = "spawn"; commandArguments = "wezterm start --class keybinds-popup -- keybinds-popup"; };

      # --- keyboard LED matrix brightness (was dropped in the prior port) ----
      # kbd_brightness_down/up live with the hardware in apps/framework/kbd-typing-leds.nix.
      # Declaring them here too made the module concat both definitions into a
      # malformed "bindss=SUPER+SUPER,F7" line, so neither key worked.

      # --- media / brightness hardware keys (XF86) ---------------------------
      volume_up                 = { modifierKeys = [ ]; flagModifiers = [ "s" ]; keySymbol = "XF86AudioRaiseVolume"; mangoCommand = "spawn_shell"; commandArguments = "pactl set-sink-volume @DEFAULT_SINK@ +5%"; };
      volume_down               = { modifierKeys = [ ]; flagModifiers = [ "s" ]; keySymbol = "XF86AudioLowerVolume"; mangoCommand = "spawn_shell"; commandArguments = "pactl set-sink-volume @DEFAULT_SINK@ -5%"; };
      volume_mute               = { modifierKeys = [ ]; flagModifiers = [ "s" ]; keySymbol = "XF86AudioMute";        mangoCommand = "spawn_shell"; commandArguments = "pactl set-sink-mute @DEFAULT_SINK@ toggle"; };
      media_play                = { modifierKeys = [ ]; flagModifiers = [ "s" ]; keySymbol = "XF86AudioPlay";        mangoCommand = "spawn_shell"; commandArguments = "playerctl play-pause"; };
      media_prev                = { modifierKeys = [ ]; flagModifiers = [ "s" ]; keySymbol = "XF86AudioPrev";        mangoCommand = "spawn_shell"; commandArguments = "playerctl previous"; };
      brightness_up             = { modifierKeys = [ ]; flagModifiers = [ "s" ]; keySymbol = "XF86MonBrightnessUp";  mangoCommand = "spawn_shell"; commandArguments = "brightnessctl set +10%"; };
      brightness_down           = { modifierKeys = [ ]; flagModifiers = [ "s" ]; keySymbol = "XF86MonBrightnessDown";mangoCommand = "spawn_shell"; commandArguments = "brightnessctl set 10%-"; };

      # --- media cluster (Insert/Home/PageUp/Delete/End/PageDown) ------------
      # media_next is the eiros override of XF86AudioNext -> Prior (PageUp).
      media_next                = { modifierKeys = [ ]; flagModifiers = [ "s" ]; keySymbol = "Prior";  mangoCommand = "spawn_shell"; commandArguments = "playerctl next"; };
      media_previous            = { modifierKeys = [ ]; flagModifiers = [ "s" ]; keySymbol = "Insert"; mangoCommand = "spawn_shell"; commandArguments = "playerctl previous"; };
      media_play_pause          = { modifierKeys = [ ]; flagModifiers = [ "s" ]; keySymbol = "Home";   mangoCommand = "spawn_shell"; commandArguments = "playerctl play-pause"; };
      media_vol_down            = { modifierKeys = [ ]; flagModifiers = [ "s" ]; keySymbol = "Delete"; mangoCommand = "spawn_shell"; commandArguments = "wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"; };
      media_mute                = { modifierKeys = [ ]; flagModifiers = [ "s" ]; keySymbol = "End";    mangoCommand = "spawn_shell"; commandArguments = "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"; };
      media_vol_up              = { modifierKeys = [ ]; flagModifiers = [ "s" ]; keySymbol = "Next";   mangoCommand = "spawn_shell"; commandArguments = "wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%+"; };
    };

    # Free-form mango settings appended verbatim to config.conf. Reproduces the eiros
    # `settings` block (minus tagrule, handled by `layout = "scroller"`, and xkb, driven
    # by itera.keyboard). Float the two popup terminals: mango matches wezterm's app_id
    # to --class; VERIFY the match key after first boot (may be `title:` not `appid:`).
    extraConfig = ''
      # eiros misc mango settings
      enable_hotarea=0
      # New windows open in the side stacks, not the center. mango's default
      # (new_is_master=1) makes every new window the master, which center_tile
      # draws in the middle. Global: in tile a new window no longer takes the
      # master slot either.
      new_is_master=0
      monocle_tab_mode=1
      deck_tab_mode=1
      idle_inhibit_ignore_visible=1
      edge_scroller_pointer_focus=0
      numlock_on=1

      # scroller sizing for the 49" ultrawide (5120px wide). mango's built-in
      # default is 0.8 = new windows fill 80% of the screen, which shoves the
      # previous window off a 5120px panel. 0.5 = new windows open half-wide, so
      # TWO fill the panel exactly and a THIRD overflows into the scrollable row
      # (SUPER+Left/Right scrolls the focused column into view). SUPER+c cycles a
      # column through quarter/third/half/two-thirds/full.
      scroller_default_proportion=0.5
      scroller_proportion_preset=0.25,0.334,0.5,0.667,1.0
      # Single window auto-fills the whole panel. mango DEFAULTS to ignoring the
      # single-window proportion (scroller_ignore_proportion_single=1), which
      # left a lone window stuck at the multi-window 1/3 width (looked like a 17"
      # monitor). Flip it off so a single window uses the dedicated single
      # proportion below (=full width); the moment a 2nd window opens they drop
      # back to scroller_default_proportion.
      scroller_ignore_proportion_single=0
      scroller_default_proportion_single=1.0
      # Left-anchor columns so they pack edge-to-edge from x=0 and fill the whole
      # 5120px panel (=0 avoids the centered-focus behavior that parked the active
      # window mid-screen with dead space on the left and the next column hanging
      # off the right). PaperWM-style: the row scrolls under a fixed left edge;
      # SUPER+Left/Right brings off-screen columns into view.
      scroller_focus_center=0

      # popup float rules
      window_rule=is_floating:1,width:960,height:720,app_id:keybinds-popup

      # Ticket Triage board always opens on workspace (tag) 2. app_id is what
      # Vivaldi --app reports for the artifact URL (read via `mmsg get all-clients`).
      window_rule=tags:2,app_id:vivaldi-claude.ai__artifact_MSgLftH5Ha26feUfYbAzjM-Default

      # Watchtower dashboard also on workspace 2. app_id derived from the URL the
      # same way (host + "_" + path, "/" -> "_"); verify with `mmsg get all-clients`.
      window_rule=tags:2,app_id:vivaldi-127.0.0.1__-Default

      # Astros palette (see hosts/common.nix for the DMS half). mango has no
      # typed color options in itera, so colors go through extraConfig; format is
      # 0xRRGGBBAA. These replace mango's compiled-in defaults (gold focuscolor,
      # grey bordercolor, brown rootcolor) at etc/mango/config.conf:131-141.
      #
      # DMS's matugen also writes ~/.config/mango/dms/colors.conf, and it could
      # be pulled in with a `source =` line instead — but it only emits
      # bordercolor/focuscolor/urgentcolor, leaving the other eight on mango's
      # unrelated defaults. Explicit values cover all of them and do not depend
      # on DMS having regenerated the file first.
      border_color=0x14508Fff
      focus_color=0xEB6E1Fff
      urgent_color=0xEF4D5Eff
      split_color=0xFF8A3Dff
      drop_color=0x3FA96B55
      maximized_screen_color=0xF5B335ff
      scratchpad_color=0x3E8FD0ff
      global_color=0xC05B8Cff
      overlay_color=0x33A8B5ff
      root_color=0x000E1Eff
      shadows_color=0x00070Fff

      # NOTE GTK_THEME is NOT set here — itera already exports it system-wide in
      # modules/nixos/desktop/theme.nix, and the duplicate line that used to sit
      # here just set the same value twice. GTK colors now come from the
      # dank-colors.css import wired up in hosts/common.nix.

      # home monitor auto-reset: moved to hosts/framework.nix (was duplicated here
      # too, causing two exec-once copies to race the same wlr-randr off/on at boot).

      # NOTE: xkb (us / pc104) is driven by itera.keyboard, not set here -- itera renders
      # xkb before extraConfig, so a duplicate line here would risk a conflicting override.
      # NOTE: tagrule scroller-on-every-tag is reproduced by `layout = "scroller"` above.
    '';
  };
}
