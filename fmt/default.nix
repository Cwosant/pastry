# fmt/default.nix
# expose the flake module and import it ourselves
{ inputs, self, ... }:
let
  imports = [
    inputs.treefmt-nix.flakeModule
    ./options.nix
    ./module.nix
  ];
in
{
  # others :
  flake.flakeModules.fmt = _: { inherit imports; };
  # dogfood :
  inherit imports;
  pastry.fmt = {
    enable = true;
    flake = "flake.nix";
  };
}
