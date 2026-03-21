{
  lib,
  stdenv,
  bun2nix,
  bun,
  fetchFromGitHub,
  makeWrapper,
  nodejs,
}:

let
  version = "0.176.1";

  src = fetchFromGitHub {
    owner = "fabro-sh";
    repo = "fabro";
    tag = "v${version}";
    hash = "sha256-RuTWDagbX4vMEzkMSrwvjujeBege2cHlgVnF+EVKwlo=";
  };
in
stdenv.mkDerivation {
  pname = "fabro-web";
  inherit version src;

  nativeBuildInputs = [
    bun2nix.hook
    bun
    makeWrapper
  ];

  bunDeps = bun2nix.fetchBunDeps {
    bunNix =
      {
        copyPathToStore,
        fetchFromGitHub,
        fetchgit,
        fetchurl,
        ...
      }:
      import ./bun.nix {
        inherit
          copyPathToStore
          fetchFromGitHub
          fetchgit
          fetchurl
          ;
        fabroSrc = src;
      };
  };

  dontUseBunInstall = true;
  dontUseBunBuild = true;

  buildPhase = ''
    runHook preBuild

    cd apps/fabro-web
    bun run build

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    mkdir -p $out/bin $out/share/fabro-web $out/node_modules $out/lib/packages
    cp -r build $out/share/fabro-web/
    cp package.json $out/share/fabro-web/
    cp -r node_modules $out/share/fabro-web/
    cp -r ../../node_modules/.bun $out/node_modules/
    cp -r ${src}/lib/packages/fabro-api-client $out/lib/packages/

    makeWrapper ${lib.getExe nodejs} $out/bin/fabro-web \
      --chdir $out/share/fabro-web \
      --add-flags "$out/share/fabro-web/node_modules/@react-router/serve/bin.js" \
      --add-flags "./build/server/index.js"

    runHook postInstall
  '';

  passthru.category = "AI Coding Agents";

  meta = with lib; {
    description = "Web UI for the Fabro server";
    homepage = "https://github.com/fabro-sh/fabro";
    changelog = "https://github.com/fabro-sh/fabro/releases/tag/v${version}";
    license = licenses.mit;
    sourceProvenance = with sourceTypes; [ fromSource ];
    mainProgram = "fabro-web";
    platforms = platforms.unix;
  };
}
