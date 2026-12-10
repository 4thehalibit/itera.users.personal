# Developer toolset carried over from eiros (gh, python, PlatformIO, make, etc.).
# PlatformIO needs nix-ld so its downloaded prebuilt toolchains can run.
{ pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    gh
    python3
    nodejs # ponytail/caveman Claude Code plugin lifecycle hooks (needs node >=18)
    platformio-core
    gnumake
    nixfmt
    fastfetch
    sox # Claude Code /voice mic recording (`rec`)
    # adb + fastboot for flashing the old tablet. No udev package or `adbusers`
    # group: systemd's 70-uaccess.rules sets ID_DEBUG_APPLIANCE=android on ADB and
    # Fastboot interfaces and tags them uaccess, so the seat-local user gets access.
    android-tools
  ];

  programs.nix-ld = {
    enable = true;
    libraries = with pkgs; [
      stdenv.cc.cc.lib
      zlib
      libgcc
    ];
  };
}
