{
  description = "Typst paper and notes with Ipe and cetz diagrams";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs =
    { nixpkgs, ... }:
    let
      inherit (nixpkgs) lib;
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
      ];
      forAllSystems = f: lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});

      # typst with its @preview packages from nixpkgs, so builds work offline
      mkTools =
        pkgs:
        let
          typst = pkgs.typst.withPackages (p: [
            p.cetz_0_5_2
            p.ctheorems_1_1_3
          ]);
        in
        [
          typst
          pkgs.typstyle
          pkgs.ipe
          pkgs.poppler-utils
          pkgs.gnumake
        ];

      # compiles both entry points; the pdfs are the output
      mkDocs =
        pkgs:
        pkgs.stdenvNoCC.mkDerivation {
          name = "documents";
          src = lib.cleanSource ./.;
          nativeBuildInputs = mkTools pkgs;
          # ipe and typst want a writable home for caches
          buildPhase = ''
            export HOME=$TMPDIR
            make build notes
          '';
          installPhase = ''
            mkdir -p $out
            cp build/*.pdf $out/
          '';
        };
    in
    {
      packages = forAllSystems (pkgs: {
        default = mkDocs pkgs;
      });

      checks = forAllSystems (pkgs: {
        build = mkDocs pkgs;
        typstyle = pkgs.runCommand "typstyle-check" { nativeBuildInputs = [ pkgs.typstyle ]; } ''
          cd ${lib.cleanSource ./.}
          typstyle --check $(find . -name '*.typ')
          touch $out
        '';
        nixfmt = pkgs.runCommand "nixfmt-check" { nativeBuildInputs = [ pkgs.nixfmt ]; } ''
          nixfmt --check ${./flake.nix}
          touch $out
        '';
      });

      devShells = forAllSystems (pkgs: {
        default = pkgs.mkShell { packages = mkTools pkgs; };
      });

      formatter = forAllSystems (pkgs: pkgs.nixfmt-tree);
    };
}
