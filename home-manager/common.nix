{ pkgs, ... }:
{
  home.packages = with pkgs; [
    bat
    fd
    ghq
    jq
    python3
    ripgrep
    trash-cli
    tree
  ];

  xdg.enable = true;

  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };
}
