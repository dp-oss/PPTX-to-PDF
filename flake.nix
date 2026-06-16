{
  description = "PPTX-to-PDF: Office Document Converter & PDF Merger (Linux TUI)";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = { self, nixpkgs, flake-utils }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = nixpkgs.legacyPackages.${system};
        python = pkgs.python312;

        pptx-to-pdf = python.pkgs.buildPythonPackage {
          pname = "pptx-to-pdf";
          version = "1.0.0";
          src = ./.;
          pyproject = true;

          nativeBuildInputs = with python.pkgs; [
            setuptools
          ];

          propagatedBuildInputs = with python.pkgs; [
            rich
            inquirerpy
            pypdf
          ];

          nativeCheckInputs = with python.pkgs; [
            pytest
            reportlab
          ];

          passthru.runtimeDeps = [ pkgs.libreoffice ];
        };

        # Create a test environment with the package installed
        pptx-to-pdf-dev = python.pkgs.buildPythonPackage {
          pname = "pptx-to-pdf-dev";
          version = "1.0.0";
          src = ./.;
          pyproject = true;

          nativeBuildInputs = with python.pkgs; [
            setuptools
          ];

          propagatedBuildInputs = with python.pkgs; [
            rich
            inquirerpy
            pypdf
            pytest
            reportlab
            ruff
            black
          ];

          # Run tests as part of the build
          checkPhase = ''
            pytest tests/
          '';

          passthru.runtimeDeps = [ pkgs.libreoffice ];
        };
      in
      {
        packages.default = pptx-to-pdf;
        packages.tests = pptx-to-pdf-dev;

        
        devShells.default = pkgs.mkShell {
          packages = with pkgs; [
            (python.withPackages (ps: with ps; [
              rich
              inquirerpy
              pypdf
              pytest
              reportlab
              ruff
              black
            ]))
            libreoffice
          ];
  
          shellHook = ''
            export PYTHONPATH="$(pwd)/src:$PYTHONPATH"
          '';
        };

      }
    );
}
