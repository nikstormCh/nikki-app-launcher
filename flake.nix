{
  description = "Native GTK4 Wayland application launcher";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    rust-overlay = {
      url = "github:oxalica/rust-overlay";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      nixpkgs,
      rust-overlay,
      ...
    }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs {
        inherit system;
        overlays = [ (import rust-overlay) ];
      };

      rustToolchain = pkgs.rust-bin.stable.latest.default.override {
        extensions = [
          "rust-src"
          "rust-analyzer"
        ];
      };
    in
    {
      devShells.${system}.default = pkgs.mkShell {
        nativeBuildInputs = with pkgs; [
          rustToolchain
          gcc
          pkg-config
          cmake
          meson
          ninja
        ];

        buildInputs = with pkgs; [
          gtk4
          gtk4-layer-shell
          glib
          pango
          cairo
          gdk-pixbuf
          wayland
          wayland-protocols
          gsettings-desktop-schemas
          adwaita-icon-theme
          hicolor-icon-theme
        ];

        RUST_SRC_PATH = "${rustToolchain}/lib/rustlib/src/rust/library";

        shellHook = ''
          export XDG_DATA_DIRS="${pkgs.adwaita-icon-theme}/share:${pkgs.hicolor-icon-theme}/share:''${GSETTINGS_SCHEMAS_PATH:-}:''${XDG_DATA_DIRS:-/usr/local/share:/usr/share}"

          echo "Rust: $(rustc --version)"
          echo "GTK: $(pkg-config --modversion gtk4)"
        '';
      };
    };
}
