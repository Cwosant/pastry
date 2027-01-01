# Flake part module to separate the module from the flake file
# TODO :
#   move away from a flake-part module and instead
#   write something that could be exposed as a non-flake output
inputs :
let

  inherit (inputs.nixpkgs) lib;
  # we could eval the module directly but it's faster to just import both functions
  # eval = (inputs.flake-parts.lib.evalFlakeModule { inherit inputs; } {
  #     imports = [ ./lib ];
  # }).flake.lib;
  inherit ((import ./lib/flake.nix inputs).flake.lib) mkFlake;
  inherit ((import ./lib/functions.nix {inherit inputs;}).flake.lib) listDir;

  # get our modules
  modules = listDir ./.;
in
mkFlake {
  inherit inputs modules;
  # pastry's own modules are already in `modules`
  importPastry = false;
}
