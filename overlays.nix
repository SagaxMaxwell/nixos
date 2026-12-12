{ inputs, system }:

final: _: {
  inherit (inputs.llm-agents.packages.${system})
    gascity
    kitesurf
    agent-browser
    pi
    ;
  inherit (inputs.mcp-servers-nix.packages.${system}) chrome-devtools-mcp;
  inherit (inputs.multiverse.packages.${system}) mvs;
  inherit (inputs) artcnn-src mpv-jumpskip-src;

  lapse =
    let
      src = final.fetchurl {
        url = "https://github.com/Schwponaco-org/lapse/releases/download/v2.6.0/lapse-linux-musl-amd64";
        hash = "sha256-wm4fRNApGRLh0kOYsdZq5uiluQw9knyjWLnAPLXGuFw=";
      };
    in
    final.runCommand "lapse-2.6.0"
      {
        nativeBuildInputs = [ final.patchelf ];
        meta.mainProgram = "lapse";
      }
      ''
        install -Dm755 ${src} "$out/bin/lapse"
        patchelf --set-interpreter ${final.musl}/lib/ld-musl-x86_64.so.1 \
          --set-rpath ${final.lib.makeLibraryPath [ final.musl ]} "$out/bin/lapse"
      '';

  material-osc = final.fetchzip {
    url = "https://github.com/brahmkshatriya/material-osc/releases/download/0.0.15/material-osc.zip";
    hash = "sha256-/9VhLMj3XY7vSH2NPQgi1XNXJvMEN4Uh/IzxjJeYY64=";
    stripRoot = false;
  };
  opengrep = final.stdenvNoCC.mkDerivation (finalAttrs: {
    pname = "opengrep";
    version = "2.1.0";
    src = final.fetchurl {
      url = "https://github.com/opengrep/opengrep/releases/download/v${finalAttrs.version}/opengrep_linux_x86";
      hash = "sha256-1qaKhMAaPY7pM/YIR97PG00P13kaJoM7MrlZIrryiXQ=";
    };
    dontUnpack = true;
    dontStrip = true;
    installPhase = ''install -Dm755 "$src" "$out/bin/opengrep"'';
    meta.mainProgram = "opengrep";
  });
  inherit (inputs.vibex.packages.${system}) vibex;

  inherit
    (import inputs.anytype-nixpkgs {
      inherit system;
      inherit (final) config;
    })
    anytype
    ;

  # steamix resolves the binary with lib.getExe, which warns without mainProgram.
  decky-loader = inputs.jovian.checks.${system}.decky-loader.overrideAttrs (old: {
    meta = old.meta // {
      mainProgram = "decky-loader";
    };
  });
  luciole = inputs.luciole.packages.${system}.default;
  inherit (inputs.omnidiff.packages.${system}) omnidiff;
  zed-delta = inputs.delta.packages.${system}.delta;
}
