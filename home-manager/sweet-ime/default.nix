{
  pkgs,
  inputs,
  ...
}:
let
  system = pkgs.stdenv.hostPlatform.system;
  sweet-ime = inputs.sweet-ime.packages.${system}.sweet-ime;
  zenz = "${inputs.self.packages.${system}.sweet-zenz}/share/sweet-ime/zenz.swz";
in
{
  i18n.inputMethod = {
    enable = true;
    type = "fcitx5";
    fcitx5 = {
      addons = [ sweet-ime ];
      waylandFrontend = true;
      settings = {
        # Sweet IME switches between kana and ASCII itself (Henkan / Muhenkan
        # / Zenkaku_Hankaku), so it is active from the start.
        globalOptions.Behavior.ActiveByDefault = true;
        inputMethod = {
          GroupOrder."0" = "Default";
          "Groups/0" = {
            Name = "Default";
            "Default Layout" = "jp";
            DefaultIM = "sweetime";
          };
          "Groups/0/Items/0".Name = "keyboard-jp";
          "Groups/0/Items/1".Name = "sweetime";
        };
      };
    };
  };

  # The romaji table (Mozc's format) replaces the built-in one as a whole.
  # Only the romaji table is managed: sweet-settings writes config.txt and
  # the other files of the directory.
  xdg.configFile."sweet-ime/romaji.tsv".source = ./romaji.tsv;
  xdg.dataFile."sweet-ime/zenz.swz".source = zenz;
}
