{ inputs, system }:

_: prev: {
  rustToolchain = prev.rust-bin.selectLatestNightlyWith (
    toolchain:
    toolchain.default.override {
      extensions = [
        "rust-src"
        "rust-analyzer"
        "miri-preview"
        "llvm-tools-preview"
      ];
    }
  );
  inherit (inputs.vykar.packages.${system}) vykar;
  inherit (inputs.hushmic.packages.${system}) hushmic;

  inherit (inputs.nixpkgs-compat.legacyPackages.${system}) devenv mcp-nixos;

  inherit (inputs.llm-agents.packages.${system})
    gascity
    kitesurf
    agent-browser
    pi
    ;
  inherit (inputs.mcp-servers-nix.packages.${system}) chrome-devtools-mcp;
  inherit (inputs.mitos.packages.${system}) mitos;
  inherit (inputs.shuck.packages.${system}) shuck;
  inherit (inputs.dnsglobe.packages.${system}) dnsglobe;
  inherit (inputs.multiverse.packages.${system}) mvs;
  inherit (inputs) artcnn-src mpv-jumpskip-src;
  tribuchet = inputs.tribuchet.packages.${system}.default;

  inherit (inputs.cleansys.packages.${system}) cleansys;
  inherit (inputs.material-osc.packages.${system}) material-osc;
  inherit (inputs.vibex.packages.${system}) vibex;

  luciole = inputs.luciole.packages.${system}.default;
  inherit (inputs.omnidiff.packages.${system}) omnidiff;
  inherit (inputs.open-pdf-studio.packages.${system}) open-pdf-studio;
  zed-delta = inputs.delta.packages.${system}.delta;
}
