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
