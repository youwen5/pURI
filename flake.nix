{
  description = "Suntheme's development and build environment";

  inputs.nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
  outputs =
    {
      self,
      nixpkgs,
    }:
    let
      supportedSystems = [
        "x86_64-linux"
        "x86_64-darwin"
        "aarch64-linux"
        "aarch64-darwin"
      ];
      forAllSystems = nixpkgs.lib.genAttrs supportedSystems;
    in
    {
      formatter = forAllSystems (system: nixpkgs.legacyPackages.${system}.nixfmt-rfc-style);

      packages = forAllSystems (
        system:
        let
          pkgs = import nixpkgs { inherit system; };
        in
        {
          default = pkgs.haskellPackages.callCabal2nix "puri" ./. { };
        }
      );

      devShells = forAllSystems (
        system:
        let
          pkgs = import nixpkgs { inherit system; };
        in
        {
          default = pkgs.haskellPackages.shellFor {
            packages = hpkgs: [ hpkgs.distribution-nixpkgs ];

            nativeBuildInputs = with pkgs; [
              haskell-language-server
              cabal-install
              haskellPackages.cabal-gild
            ];

            inputsFrom = [ self.packages.${system}.default ];
          };
        }
      );
    };
}
