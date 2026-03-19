{
  lib,
  fetchFromGitHub,
  fetchCargoVendor,
  rustPlatform,
  pkg-config,
  git,
  openssl,
  sqlite,
  versionCheckHook,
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
rustPlatform.buildRustPackage {
  pname = "fabro";
  inherit version src;

  cargoDeps = fetchCargoVendor {
    inherit src;
    hash = "sha256-Ztmgz+zQvU/YeV2dnQ4w+oFm2pbFbB4tcxPCobr4X+E=";
  };

  cargoBuildFlags = [
    "--package"
    "fabro-cli"
    "--features"
    "server,exedev,sleep_inhibitor"
  ];

  nativeBuildInputs = [
    git
    pkg-config
  ];

  buildInputs = [
    openssl
    sqlite
  ];

  doCheck = false;

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  passthru.category = "AI Coding Agents";

  meta = with lib; {
    description = "Open source dark software factory for expert engineers";
    homepage = "https://github.com/fabro-sh/fabro";
    changelog = "https://github.com/fabro-sh/fabro/releases/tag/v${version}";
    license = licenses.mit;
    sourceProvenance = with sourceTypes; [ fromSource ];
    mainProgram = "fabro";
    platforms = platforms.unix;
  };
}
