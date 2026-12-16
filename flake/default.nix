# flake/default.nix
# expose our flake tooling
args@{ inputs, ... }:
{

  # dogfooding
  imports = [ ./module.nix ];

  # add our flake center module
  flake.flakeModules = rec {
    # add our module as import
    flake = _: {
      imports = [ ./module.nix ];
    };
    # make the flake  module the default
    default = inputs.nixpkgs.lib.mkDefault flake;
  };
  # provide lib functions
  flake.lib = {
    compat = import ./compat.nix;
    mkFlake = import ./mkflake.nix inputs;
  };
}
