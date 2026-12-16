# devenv/default.nix
# expose flake parts module and use it ourself
args@{ inputs, self, ... }:
let
  # import apply our module
  module = inputs.nixpkgs.lib.modules.importApply ./module.nix args;
in
{
  # dogfooding
  imports = [ module ];
  flake.flakeModules = {
    devenv = _: { imports = [ module ]; };
  };
  # set our own root, users will have to do the same
  flake.pastry.flake.root = self;

}
