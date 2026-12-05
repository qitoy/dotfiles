{
  pkgs,
  inputs,
  ...
}:
let
  inherit (pkgs) lib;
  system = pkgs.stdenv.hostPlatform.system;
  sweet-ime = inputs.sweet-ime.packages.${system}.sweet-ime;
  zenz = "${inputs.self.packages.${system}.sweet-zenz}/share/sweet-ime/zenz.swz";

  # The kana table of goda-skk (skkeleton's format), as the romaji table of
  # Sweet IME (Mozc's format). It replaces the built-in table as a whole.
  # The functions of SKK (katakana, abbrev, ...) have no rows here.
  romajiTable =
    let
      table = lib.importJSON ../../vim/rc/goda-skk/gact10_dvp.json;
      keys = {
        "<s-,>" = "<";
        "<s-.>" = ">";
      };
      # Space converts and never reaches the table.
      rules = lib.filterAttrs (from: v: builtins.isList v && !lib.hasInfix " " from) table;
    in
    lib.concatLines (
      lib.mapAttrsToList (
        from: v: lib.concatStringsSep "\t" ([ (keys.${from} or from) ] ++ v)
      ) rules
    );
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

  # Only the romaji table is managed: sweet-settings writes config.txt and
  # the other files of the directory.
  xdg.configFile."sweet-ime/romaji.tsv".text = romajiTable;
  xdg.dataFile."sweet-ime/zenz.swz".source = zenz;

  # Kana-kanji conversion of goda-skk (vim/rc/goda-skk/main.go).
  systemd.user.services.sweet-server = {
    Unit.Description = "sweet-server (kana-kanji conversion of Sweet IME)";
    Service = {
      ExecStart = "${sweet-ime}/bin/sweet-server ${sweet-ime}/share/sweet-ime/system.dict --zenz ${zenz}";
      Restart = "on-failure";
    };
    Install.WantedBy = [ "default.target" ];
  };
}
