{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
}: let
  pname = "lightpanda";
  version = "1.0.4";

  srcs = {
    x86_64-linux = fetchurl {
      url = "https://github.com/lightpanda-io/browser/releases/download/${version}/lightpanda-x86_64-linux";
      hash = "sha256-fSJlESmQEgOr25XGT0kGnEnoj1IR9NjExoKMEjxK2rQ=";
    };
    aarch64-linux = fetchurl {
      url = "https://github.com/lightpanda-io/browser/releases/download/${version}/lightpanda-aarch64-linux";
      hash = "sha256-8CHUmgtm0HvyYz+OAIcLkHUpNRb4cmlbDKSutYSLbqg=";
    };
  };
in
  stdenv.mkDerivation {
    inherit pname version;

    src = srcs.${stdenv.hostPlatform.system} or srcs.x86_64-linux;

    dontUnpack = true;

    nativeBuildInputs = [autoPatchelfHook];

    installPhase = ''
      runHook preInstall
      install -Dm755 $src $out/bin/lightpanda
      runHook postInstall
    '';

    meta = {
      description = "Headless browser designed for AI and automation";
      homepage = "https://lightpanda.io";
      license = lib.licenses.agpl3Only;
      mainProgram = "lightpanda";
      platforms = builtins.attrNames srcs;
      sourceProvenance = [lib.sourceTypes.binaryNativeCode];
    };
  }
