{
  lib,
  buildGoModule,
  fetchFromGitHub,
  pkg-config,
  sdl3,
  freetype,
  fontconfig,
}:
buildGoModule rec {
  pname = "ng";
  version = "0.14.1";
  src = fetchFromGitHub {
    owner = "Shougo";
    repo = "ng";
    rev = "v${version}";
    hash = "sha256-x8a85vnLq+XrxPL38OevoJ/07TrwqY3LPxmwTQw4xIM=";
  };
  vendorHash = null;
  subPackages = [ "cmd/ng" ];
  nativeBuildInputs = [ pkg-config ];
  buildInputs = [
    sdl3
    freetype
    fontconfig
  ];
  ldflags = [
    "-s"
    "-w"
    "-X main.version=v${version}"
  ];
  doCheck = false;
  postInstall = ''
    install -Dm644 assets/ng.desktop -t $out/share/applications
    cp -r assets/icons $out/share/
  '';
  meta = {
    description = "New minimal Neovim GUI client written in Go";
    homepage = "https://github.com/Shougo/ng";
    license = lib.licenses.mit;
    mainProgram = "ng";
    platforms = lib.platforms.linux;
  };
}
