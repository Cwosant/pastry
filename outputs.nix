# Flake part module to separate the module from the flake file
# TODO :
#   move away from a flake-part module and instead
#   write something that could be exposed as a non-flake output
inputs :
let
  inherit (inputs.nixpkgs) lib;
  mkFlake = import ./flake/_mkflake.nix inputs;

  # we could eval the module directly but it's faster to just import
  # eval = (inputs.flake-parts.lib.evalFlakeModule { inherit inputs; } {
  #     imports = [ ./lib ];
  # }).flake.lib;
  pastryLib = (import ./lib/module.nix {inherit inputs;}).flake.lib;
  modules = pastryLib.listDirDefault ./.;
in
mkFlake inputs
{
  imports = modules;
}
