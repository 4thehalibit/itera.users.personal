# Logitech LIFT thumb buttons send Alt+Left / Alt+Right while tuios has focus.
#
# tuios already binds alt+left / alt+right to "focus the pane to the left/right"
# (`tuios keybinds explain alt+left`), so the mouse only has to type the chord.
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
# Button codes: HID back/forward normally arrive as BTN_SIDE (275) / BTN_EXTRA
# (276). BTN_BACK (278) / BTN_FORWARD (277) are mapped too in case this mouse
# reports them that way; the unused pair is inert.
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
    (mapButton 275 "KEY_LEFT") # BTN_SIDE, back
    (mapButton 278 "KEY_LEFT") # BTN_BACK
    (mapButton 276 "KEY_RIGHT") # BTN_EXTRA, forward
    (mapButton 277 "KEY_RIGHT") # BTN_FORWARD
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

  systemd.user.services.tuios-thumb-buttons = {
    description = "Thumb buttons send Alt+Left/Right only while tuios (wezterm) has focus";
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
