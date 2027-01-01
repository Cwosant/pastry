# packages/default.nix
# expose the flake module and import it ourselves
_:
let
  imports = [
    ./module.nix
    ./options.nix
  ];
in
{
  # self
  inherit imports;
  pastry.packages.enable = true;
  # expose as a flake module for consumers
  flake.flakeModules.packages = _: {
    inherit imports;
  };
}
