# lib/options.nix
# declare the option so we can merge flake.lib
{ inputs, ... }:
let
  # use the nixpkgs lib;
  inherit (inputs.nixpkgs) lib;
  # reuse option types for both root and perSystem
  libOption = lib.mkOption {
    type = with lib.types; lazyAttrsOf raw;
    default = { };
    description = "helper functions exposed by pastry";
  };
in
{
  options = {
    # default pastry option to have a flake
    pastry = {
      flake = {
        root = lib.mkOption {
          description = "path to root of flake";
          type = with lib.types; nullOr path;
          default = null;
        };
      };
      # option for pastry.lib
      lib = libOption;
    };
    # option for users lib having a root `lib`
    lib = libOption;

    # `flake.lib` output (mergeable)
    flake = inputs.flake-parts.lib.mkSubmoduleOptions {
      lib = libOption;
    };

    # option for perSystem lib
    perSystem = inputs.flake-parts.lib.mkPerSystemOption {
      options = {
        lib = libOption;
      };
    };
  };
}
