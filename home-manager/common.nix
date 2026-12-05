{ pkgs, ... }:
{
  home.packages = with pkgs; [
    bat
    deno
    fd
    ghq
    jq
    opencode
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
