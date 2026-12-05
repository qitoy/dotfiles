{
  pkgs,
  inputs,
  ...
}:
let
  selfpkgs = inputs.self.packages.${pkgs.stdenv.hostPlatform.system};
  cargo-equip = inputs.cargo-equip.packages.${pkgs.stdenv.hostPlatform.system}.default;
in
{
  home.packages = [
    selfpkgs.cargo-compete
    cargo-equip
    pkgs.cargo-udeps
    pkgs.python3Packages.online-judge-tools
    pkgs.python3Packages.online-judge-api-client
  ];
}
