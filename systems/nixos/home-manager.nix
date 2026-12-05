{
  pkgs,
  username,
  ...
}:
{
  home.username = username;
  home.homeDirectory = "/home/${username}";

  # This value determines the Home Manager release that your configuration is
  # compatible with. This helps avoid breakage when a new Home Manager release
  # introduces backwards incompatible changes.
  #
  # You should not change this value, even if you update Home Manager. If you do
  # want to update the value, then make sure to first check the Home Manager
  # release notes.
  home.stateVersion = "25.05"; # Please read the comment before changing.

  imports = [
    ../../home-manager
  ];

  home.packages = with pkgs; [
    # command
    ffmpeg
    brightnessctl
    imagemagick
    ghostscript
    vhs

    ## rust
    rustup
    cargo-udeps

    # gui
    thunar
    # Native Wayland, so that fcitx5 reads keys with the keymap of niri
    # (under XWayland it uses its own layout and Dvorak is lost).
    (vivaldi.override {
      commandLineArgs = "--ozone-platform=wayland --enable-wayland-ime --wayland-text-input-version=3";
    })
  ];

  home.sessionVariables = { };

  home.pointerCursor = {
    enable = true;
    gtk.enable = true;
    x11.enable = true;
    name = "macOS";
    package = pkgs.apple-cursor;
    size = 22;
  };
  gtk.enable = true;

  programs.opam.enable = true;

  programs.imv.enable = true;

  services.cliphist.enable = true;
}
