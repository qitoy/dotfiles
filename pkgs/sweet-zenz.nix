{
  lib,
  fetchurl,
  linkFarm,
  runCommand,
  sweet-ime,
}:
let
  # zenz-v3.1-xsmall (CC BY-SA 4.0), pinned as in scripts/get-zenz.sh of Sweet IME.
  model = linkFarm "zenz-v3.1-xsmall" (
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
# The model reranking the candidates of Sweet IME, packed as zenz.swz.
runCommand "sweet-zenz-v3.1-xsmall"
  {
    meta.license = lib.licenses.cc-by-sa-40;
  }
  ''
    mkdir -p $out/share/sweet-ime
    ${sweet-ime}/bin/sweet-zenz-pack ${model} $out/share/sweet-ime/zenz.swz
  ''
