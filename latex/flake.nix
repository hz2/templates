{
  description = "LaTeX paper and notes with Ipe diagrams";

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

      # only what preamble/packages.tex loads; add a package here when you add a \usepackage
      mkTex =
        pkgs:
        pkgs.texlive.combine {
          inherit (pkgs.texlive)
            scheme-small
            latexmk
            biber
            biblatex
            thmtools
            algorithms
            algorithmicx
            enumitem
            float
            fancyhdr
            tcolorbox
            environ
            tikzfill
            pdfcol
            soul
            braket
            ;
        };

      mkTools = pkgs: [
        (mkTex pkgs)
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
          # ipe and latexmk want a writable home for caches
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
