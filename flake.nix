{
  description = "Rust flake";
  inputs =
    {
      rust-overlay = {
        url = "github:oxalica/rust-overlay";
        inputs.nixpkgs.follows = "nixpkgs";
      };
      nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    };
  
  outputs = { self, nixpkgs, rust-overlay, ... }:
    let
     system = "x86_64-linux";
     pkgs = import nixpkgs {
       inherit system;
       overlays = [ (import rust-overlay) ];
     };  
     rustToolchain = pkgs.rust-bin.stable."1.93.0".minimal.override {
       extensions = [ "rust-src" "rustfmt" "clippy" ];
     };
    in
    {
      devShells.${system}.default = pkgs.mkShell
      {
        packages = with pkgs; [
          rustToolchain
          pkg-config
        ];
        buildInputs = with pkgs; [
          wayland
          libxkbcommon
          libglvnd
          libX11
          libXi
        ];
        shellHook = ''
          export LD_LIBRARY_PATH=${pkgs.lib.makeLibraryPath (with pkgs; [
            wayland
            libxkbcommon
            libglvnd
            libX11
            libXi
          ])}:$LD_LIBRARY_PATH
        '';
      };
    };
}
