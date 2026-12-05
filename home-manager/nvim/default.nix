{
  config,
  pkgs,
  inputs,
  ...
}:
let
  selfpkgs = inputs.self.packages.${pkgs.stdenv.hostPlatform.system};
in
{
  # Neovim GUI
  home.packages = [ selfpkgs.ng ];

  home.file =
    let
      base = ".cache/goda-pm/_generated";
    in
    pkgs.lib.attrsets.foldlAttrs (
      acc: name: drv:
      acc // { "${base}/${name}".source = drv; }
    ) { } (import ./plugins.nix { inherit pkgs; });
  # Kana-kanji conversion of goda-skk (vim/rc/goda-skk/main.go).
  systemd.user.services.sweet-server = {
    Unit.Description = "sweet-server (kana-kanji conversion of Sweet IME)";
    Service = {
      ExecStart =
        let
          data = "${selfpkgs.sweet-server}/share/sweet-ime";
        in
        "${pkgs.lib.getExe selfpkgs.sweet-server} ${data}/system.dict --zenz ${data}/zenz.swz";
      Restart = "on-failure";
    };
    Install.WantedBy = [ "default.target" ];
  };
  xdg.configFile = {
    "nvim".source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/vim";
  };
  programs.neovim = {
    enable = true;
    package = inputs.neovim-nightly-overlay.packages.${pkgs.stdenv.hostPlatform.system}.default;
    extraPackages = with pkgs; [
      clang-tools
      copilot-language-server
      go
      nixd
      nixfmt
      nodejs
      python3Packages.python-lsp-server
      taplo
      texlab
      vim-language-server
      # zathura
    ];
    defaultEditor = true;
    sideloadInitLua = true;
    withRuby = false;
    withPython3 = false;
  };
}
