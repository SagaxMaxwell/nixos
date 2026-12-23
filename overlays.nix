{ inputs, system }:

final: _: {
  inherit (inputs.llm-agents.packages.${system})
    gascity
    kitesurf
    agent-browser
    pi
    ;
  inherit (inputs.mcp-servers-nix.packages.${system}) chrome-devtools-mcp;
  inherit (inputs.mitos.packages.${system}) mitos;
  inherit (inputs.oxssh.packages.${system}) oxssh;
  inherit (inputs.dnsglobe.packages.${system}) dnsglobe;
  inherit (inputs.multiverse.packages.${system}) mvs;
  inherit (inputs) artcnn-src mpv-jumpskip-src;
  tribuchet = inputs.tribuchet.packages.${system}.default;

  lapse =
    let
      src = final.fetchurl {
        url = "https://github.com/Schwponaco-org/lapse/releases/download/v2.6.0/lapse-linux-musl-amd64";
        hash = "sha256-wm4fRNApGRLh0kOYsdZq5uiluQw9knyjWLnAPLXGuFw=";
      };
      muslLib = "${final.lib.getLib final.musl}/lib";
    in
    final.writeShellApplication {
      name = "lapse";
      text = ''
        exec ${muslLib}/ld-musl-x86_64.so.1 --library-path ${muslLib} ${src} "$@"
      '';
    };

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
