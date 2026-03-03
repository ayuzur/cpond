{
  description = "cpond";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs?ref=nixos-unstable";
    systems.url = "github:nix-systems/default";
  };

  outputs =
    {
      nixpkgs,
      systems,
      self,
      ...
    }:
    let
      inherit (nixpkgs) lib;
      forEachPkgs = f: lib.genAttrs (import systems) (system: f nixpkgs.legacyPackages.${system});
    in
    {
      packages = forEachPkgs (
        pkgs:
        let
          recipe =
            {
              stdenv,
              ncurses6,
            }:
            stdenv.mkDerivation (finalAttrs: {
              pname = "cpond";
              version = self.shortRev or self.dirtyShortRev or "dirty";

              src = ./.;

              buildInputs = [ ncurses6 ];

              installPhase = ''
                install -Dm755 cpond $out/bin/cpond
              '';

              meta = {
                description = "Procedurally animated fish for your terminal";
                homepage = "https://github.com/ayuzur/cpond";
                license = lib.licenses.mit;
                mainProgram = "cpond";
                platforms = lib.platforms.all;
              };
            });
        in
        {
          default = pkgs.callPackage recipe { };
        }
      );
    };
}
