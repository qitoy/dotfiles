{
  lib,
  rustPlatform,
  fetchFromGitHub,
  fetchurl,
  linkFarm,
  unzip,
}:
let
  # The versions of the data follow nix/package.nix of Sweet IME.
  mozc = fetchFromGitHub {
    owner = "google";
    repo = "mozc";
    rev = "1527a4cd1217cec4611cd4bc8d46f8c66ea79e6a";
    sparseCheckout = [ "src/data/dictionary_oss" ];
    hash = "sha256-mVCR2y4YQSpYNOk1NQxl/HVGD5vMqNx1fDG2lIOJpqg=";
  };
  sudachiVersion = "20261015";
  sudachiLexicons =
    lib.mapAttrsToList
      (
        name: hash:
        fetchurl {
          inherit hash;
          url = "https://sudachi.s3.ap-northeast-1.amazonaws.com/sudachidict-raw/v1/${sudachiVersion}/${name}.zip";
        }
      )
      {
        small_lex = "sha256-mBt4zcUyzgWLNMds2azTyabHccwM5SjX3pJCSyEXISU=";
        core_lex = "sha256-6awGIi8M5AGg/vmxKeYek9WeP/OVobA39JiWLuW4rYs=";
        notcore_lex = "sha256-FgctdavmoEiUeqy87P4atlogCWWp8d23zqs2Y0j6IfI=";
      };
  # zenz-v3.1-xsmall (CC BY-SA 4.0), pinned as in scripts/get-zenz.sh.
  zenzModel = linkFarm "zenz-v3.1-xsmall" (
    lib.mapAttrsToList
      (name: sha256: {
        inherit name;
        path = fetchurl {
          inherit sha256;
          url = "https://huggingface.co/Miwa-Keita/zenz-v3.1-xsmall/resolve/a728931c8b4867a53ca33d1ff3fe7360b0f15cd5/${name}";
        };
      })
      {
        "config.json" = "f793a49ae5da26a64d24c832e63fa0418181e91e4e3df8f5586a0156a70b93dc";
        "vocab.json" = "67fd752abb091e649a9bb08bcb2b52b27cd6e3893ff5ee6e391e5555c0a90e0f";
        "merges.txt" = "dde8cf4cc72f4d6eb7461a1c7dde6847916f0ad405395238aaf67501e2803ca7";
        "model.safetensors" = "83d614498cd4cffead7c030539e37e802559db25843e8caf7a551e8549653210";
      }
  );
in
rustPlatform.buildRustPackage {
  pname = "sweet-server";
  version = "1.4.1-unstable-2026-12-05";
  src = fetchFromGitHub {
    owner = "frost-1256";
    repo = "sweet-ime";
    rev = "f8295868f95cf99629ca27c73fc1fdc0e2876601";
    hash = "sha256-453RyTMzqGPXdRX6zTuAgzQBmD2jorBy+cPX9DymIEk=";
  };
  cargoHash = "sha256-3wEqegcA3jLdXTlrjzRO7wetKii5XTG4h+rKvvSlof8=";
  cargoBuildFlags = [
    "-p"
    "sweet-server"
    "-p"
    "sweet-dictc"
    "-p"
    "sweet-zenz"
  ];
  nativeBuildInputs = [ unzip ];
  doCheck = false;

  postBuild = ''
    bin=$(dirname "$(find target -type f -name sweet-dictc -perm -u+x | head -n1)")
    sudachi_dir=$NIX_BUILD_TOP/sudachidict
    mkdir -p "$sudachi_dir"
    for zip in ${lib.escapeShellArgs (map toString sudachiLexicons)}; do
      unzip -q "$zip" -d "$sudachi_dir"
    done
    "$bin/sweet-dictc" ${mozc}/src/data/dictionary_oss system.dict "$sudachi_dir"
    "$bin/sweet-zenz-pack" ${zenzModel} zenz.swz
  '';

  postInstall = ''
    install -Dm644 system.dict -t $out/share/sweet-ime
    install -Dm644 zenz.swz -t $out/share/sweet-ime
  '';

  meta = {
    description = "Kana-kanji conversion server of Sweet IME with the API of karukan-server";
    homepage = "https://github.com/frost-1256/sweet-ime";
    license = with lib.licenses; [
      mit
      cc-by-sa-40
    ];
    mainProgram = "sweet-server";
    platforms = lib.platforms.linux;
  };
}
