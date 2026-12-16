{ inputs, system }:

final: _: {
  inherit (inputs.llm-agents.packages.${system})
    gascity
    kitesurf
    agent-browser
    pi
    ;
  inherit (inputs.mcp-servers-nix.packages.${system}) chrome-devtools-mcp;
  tribuchet = inputs.tribuchet.packages.${system}.default;
  gptme = final.writeShellApplication {
    name = "gptme";
    runtimeInputs = [ final.uv ];
    text = ''
      exec uv tool run \
        --python ${final.lib.getExe final.python313} \
        --no-python-downloads \
        --from gptme==0.39.0 \
        gptme "$@"
    '';
  };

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

  inherit (inputs.cleansys.packages.${system}) cleansys;
  inherit (inputs.material-osc.packages.${system}) material-osc;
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

  # steamix resolves the binary with lib.getExe, which warns without mainProgram.
  decky-loader = inputs.jovian.checks.${system}.decky-loader.overrideAttrs (old: {
    meta = old.meta // {
      mainProgram = "decky-loader";
    };
  });
  luciole = inputs.luciole.packages.${system}.default;
  inherit (inputs.omnidiff.packages.${system}) omnidiff;
  inherit (inputs.open-pdf-studio.packages.${system}) open-pdf-studio;
  zed-delta = inputs.delta.packages.${system}.delta;
}
