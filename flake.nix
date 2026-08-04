{
  description = "Rust flake";
  inputs = {
    rust-overlay = {
      url = "github:oxalica/rust-overlay";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    naersk = {
      url = "github:nix-community/naersk";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
  };

  outputs =
    {
      self,
      nixpkgs,
      rust-overlay,
      naersk,
      ...
    }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs {
        inherit system;
        overlays = [ (import rust-overlay) ];
      };
      rustToolchain = pkgs.rust-bin.stable."1.93.0".minimal.override {
        extensions = [
          "rust-src"
          "rustfmt"
          "clippy"
        ];
      };
      naersk' = pkgs.callPackage naersk {
        cargo = rustToolchain;
        rustc = rustToolchain;
      };
      runtimeDeps = with pkgs; [
        wayland
        libxkbcommon
        libglvnd
        libX11
        libXi
      ];
    in
    {
      devShells.${system}.default = pkgs.mkShell {
        packages = with pkgs; [
          rustToolchain
          pkg-config
        ];
        buildInputs = runtimeDeps;
        shellHook = "export LD_LIBRARY_PATH=${pkgs.lib.makeLibraryPath runtimeDeps}:$LD_LIBRARY_PATH";
      };

      packages.${system}.default = naersk'.buildPackage {
        src = ./.;
        nativeBuildInputs = [
          pkgs.pkg-config
          pkgs.makeWrapper
        ];
        buildInputs = runtimeDeps;
        postInstall = ''
          wrapProgram $out/bin/crawler-rs \
            --prefix LD_LIBRARY_PATH : "${pkgs.lib.makeLibraryPath runtimeDeps}"
        '';
      };
    };
}
