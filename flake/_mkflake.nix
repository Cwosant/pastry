# helper library for flake part
# avoid writing endlessly the same glue code
outer@{
  self,
  flake-parts,
  nixpkgs,
  ...
}:
let
  inherit (nixpkgs) lib;
in
# simple helper
inputs: args:
flake-parts.lib.mkFlake
  # pass all inputs to flake-parts
  { inputs = outer // inputs; }
  # top function
  (
    top:
    {
      # default to most common systems. avoid having all
      # linux architectures and freebsd support by default
      # we could replace by "lib.systems.flakeExposed"
      # if we wanted to slow down evaluation of flake show
      systems = [
        "x86_64-linux"
        "aarch64-darwin"
      ];
      imports = [ builtins.attrValues self.flakeModules] ++ flake-parts.flakeModule;
    }
    // (
      # allow to pass a function for arguments
      if (builtins.isFunction args)
      then (args top) else args)
  )
