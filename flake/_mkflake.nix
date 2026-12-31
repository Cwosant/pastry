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
{ inputs, modules } :
let
  filtered = with lib; lists.partition isPath modules;
  pathMods = filtered.right;
  rawMods = filtered.wrong;
  # args = if (builtins.isFunction args) then (args top) else args)
in
flake-parts.lib.mkFlake
  # pass all inputs to flake-parts
  { inputs = outer // inputs; }
  # top function
  (
    top:
    lib.mkMerge ([
    {
      # default to most common systems. avoid having all
      # linux architectures and freebsd support by default
      # we could replace by "lib.systems.flakeExposed"
      # if we wanted to slow down evaluation of flake show
      systems = [
        "x86_64-linux"
        "aarch64-darwin"
      ];
      # import this flake and your modules
      imports = (builtins.attrValues self.flakeModules)
      ++ [flake-parts.flakeModules.flakeModules]
      ++ pathMods;
    }
    # don't forget raw modules;
    ] ++ rawMods)
  )
