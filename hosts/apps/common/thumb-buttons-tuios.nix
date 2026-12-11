# Logitech LIFT thumb buttons cycle tuios windows (back = previous, forward =
# next) while tuios has focus.
#
# tuios already binds alt+p / alt+n in terminal mode to terminal_prev_window /
# terminal_next_window (`tuios keybinds list`), so the mouse only has to type
# the chord. NOT alt+left / alt+right: those are directional (terminal_focus_*),
# and with windows stacked above and below they skip or miss panes. The
# prev/next pair walks every window regardless of position.
#
# WHY input-remapper + a focus watcher, not something lighter:
#   - mango's mousebind only runs compositor actions; it cannot type a key into
#     the focused client. input-remapper injects through uinput, so it works
#     over the LIFT's Bluetooth link and does not care about the compositor.
#   - input-remapper has no per-window rules. A preset is either injecting (the
#     device is grabbed) or stopped (buttons act as normal back/forward), so a
#     user service watches mango's focus stream and starts/stops the preset.
#     Outside tuios the thumb buttons stay native browser back/forward.
#
# tuios runs inside wezterm, which here is an Xwayland client with appid
# org.wezfurlong.wezterm (see wezterm.nix), so the match is on that appid, not
# the window title: any wezterm window turns the remap on.
#
# Output uses evdev names (KEY_LEFTALT, KEY_LEFT): the X keysym names (Alt_L,
# Left) do not validate because input-remapper finds no xmodmap here.
#
# Button codes read from the mouse itself (2026-12-11): the back thumb button
# sends BTN_SIDE (275), the forward one BTN_EXTRA (276).
#
# ponytail: if the mouse reconnects (Bluetooth sleep/wake) while tuios stays
# focused, the preset is off until focus leaves and returns. Fix would be
# input-remapper's udev autoload (off by default upstream, issue 140).
{ pkgs, ... }:
let
  device = "LIFT Mouse";
  preset = "tuios-thumb";
  configDir = ".config/input-remapper-2";
  weztermAppId = "org.wezfurlong.wezterm";

  # EV_KEY is event type 1.
  mapButton = code: key: {
    input_combination = [
      {
        type = 1;
        inherit code;
      }
    ];
    target_uinput = "keyboard";
    output_symbol = "modify(KEY_LEFTALT, key(${key}))";
    mapping_type = "key_macro";
  };

  presetJson = builtins.toJSON [
    (mapButton 275 "KEY_P") # BTN_SIDE, back: previous window
    (mapButton 276 "KEY_N") # BTN_EXTRA, forward: next window
  ];

  watcher = pkgs.writeShellScript "tuios-thumb-buttons" ''
    ctl=${pkgs.input-remapper}/bin/input-remapper-control
    cfg="$HOME/${configDir}"
    state=

    # Retry on failure (state only advances on success), so a stop sent while
    # the mouse is away is repeated on the next focus event.
    apply() {
      if [ "$1" = start ]; then
        "$ctl" --config-dir "$cfg" --command start --device "${device}" --preset "${preset}"
      else
        "$ctl" --config-dir "$cfg" --command stop --device "${device}"
      fi
    }

    # mmsg prints one JSON object per focus change; title changes repeat the
    # appid, which the state check below ignores.
    /run/current-system/sw/bin/mmsg watch focusing-client \
      | ${pkgs.jq}/bin/jq --unbuffered -r '.appid // ""' \
      | while read -r appid; do
          if [ "$appid" = "${weztermAppId}" ]; then want=start; else want=stop; fi
          [ "$want" = "$state" ] && continue
          if apply "$want"; then state=$want; fi
        done
  '';
in
{
  # Root daemon that owns uinput. No udev autoload rules (see ponytail above).
  services.input-remapper.enable = true;

  hjem.users.vwestberg.files."${configDir}/presets/${device}/${preset}.json".text = presetJson;

  # input-remapper-control and the daemon both refuse a config dir without
  # config.json ("does not exist", exit 6), so every start/stop failed until this
  # existed. The version matches the package so the per-call migration finds
  # nothing to do and never tries to write this read-only store symlink.
  hjem.users.vwestberg.files."${configDir}/config.json".text = builtins.toJSON {
    version = pkgs.input-remapper.version;
    autoload = { };
  };

  systemd.user.services.tuios-thumb-buttons = {
    description = "Thumb buttons send Alt+P/Alt+N only while tuios (wezterm) has focus";
    wantedBy = [ "graphical-session.target" ];
    after = [ "graphical-session.target" ];
    partOf = [ "graphical-session.target" ];
    serviceConfig = {
      ExecStart = "${watcher}";
      # mmsg exits when mango goes away or its socket is not up yet; retry.
      Restart = "always";
      RestartSec = "5s";
    };
  };
}
