{
  inputs,
  ...
}:
{
  imports = [
    inputs.noctalia.homeModules.default
  ];

  # Clipboard history of the clipboard widget.
  services.cliphist.enable = true;

  programs.noctalia = {
    enable = true;

    settings = {
      config_version = 2;

      bar = {
        position = "top";
        margin_ends = 0;
        widgets = {
          start = [
            "session"
            "control-center"
            "launcher"
            "wallpaper"
          ];
          center = [ "workspaces" ];
          end = [
            "notifications"
            "clipboard"
            "network"
            "bluetooth"
            "volume"
            "brightness"
            "battery"
            "clock"
          ];
        };
      };

      widget = {
        clock = {
          format = "{:%Y-%m-%d} {:%H:%M:%S}";
        };
      };
    };
  };
}
