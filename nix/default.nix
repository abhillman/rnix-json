inputs:
let
  inherit (inputs) self nixpkgs;
  forAllSystems = nixpkgs.lib.genAttrs nixpkgs.lib.systems.flakeExposed;

  toml = builtins.fromTOML (builtins.readFile ../Cargo.toml);

  app =
    {
      lib,
      rustPlatform,
      pkg-config,
      openssl,
      ...
    }:
    rustPlatform.buildRustPackage (finalAttrs: {
      pname = toml.package.name;
      version = toml.package.version;
      src = ./..;
      cargoLock.lockFile = ../Cargo.lock;

      nativeBuildInputs = [ pkg-config ];
      buildInputs = [ openssl ];

      meta = {
        description = toml.package.description;
        license = lib.licenses.mit;
      };
    });

  packages = forAllSystems (
    system:
    let
      pkgs = import nixpkgs { inherit system; };
      default = pkgs.callPackage app { };
    in
    {
      inherit default;
      ${toml.package.name} = default;
    }
  );

in
{
  inherit packages;
}
