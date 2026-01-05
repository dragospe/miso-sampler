{
  inputs = {
    miso.url = "github:dmjio/miso";
    nixpkgs.follows = "miso/nixpkgs";
  };

  outputs = inputs:
    inputs.miso.inputs.flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = import inputs.nixpkgs {
          inherit system;
          # Miso's overlays
          overlays = [ (import "${inputs.miso}/nix/overlay.nix") ];
        };
      in
      {
      devShell = inputs.miso.outputs.devShells.${system}.default;
      devShells.wasm = inputs.miso.outputs.devShells.${system}.wasm.overrideAttrs ( drv: {
        buildInputs = with pkgs;
          drv.buildInputs ++ [
            ghcid # GHCi daemon; auto-reloading in the repl on file change
            haskell-language-server
            fourmolu # Code formatter; see fourmolu.yaml
            hlint # Code linter
            haskellPackages.cabal-fmt # Cabal file formatter
            ];
      } );

      devShells.hls = inputs.miso.outputs.devShells.${system}.hls;
      devShells.ghcjs = inputs.miso.outputs.devShells.${system}.ghcjs;
    });

}

