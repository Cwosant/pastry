# devshell for rust
# TODO : add option to select fenix toolchain (ie switch between minimal/complete)
{
  self,
  withSystem,
  inputs,
  config,
  ...
}:
{
  imports = [./options.nix];
  perSystem =
    {
      pkgs,
      lib,
      system,
      ...
    }:
    with builtins;
    with pkgs;
    {
      # built dev shell with everything
      devShells.rust = lib.mkIf config.pastry.rust.enable (mkShell {
          packages = [
              inputs.fenix.packages.${system}.default.toolchain
          ];
        });
    };
}
