# flake/module.nix
# the flake-parts module for managing flakes
# (Kinda meta)
{
  inputs,
  ...
}:
let
  inherit (inputs.nixpkgs) lib;
in
{
  # just add the option
  options.pastry.flake = {
    root = lib.mkOption {
      description = "path to root of flake";
      type = with lib.types; nullOr path;
      default = null;
    };
  };
}
