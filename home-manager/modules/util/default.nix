{
  lib,
  config,
  ...
}:
let
  inherit (lib) mkOption types;
in
{
  options.qitoy.util = {
    user = {
      name = mkOption {
        type = types.str;
        default = config.home.username;
      };
      email = mkOption {
        type = types.str;
        default = "";
      };
    };
  };
}
