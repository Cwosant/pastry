# helper library for flake part
# avoid writing endlessly the same glue code
outer@{
  self,
  flake-parts,
  import-tree,
  nixpkgs,
  ...
}:
let
  inherit (nixpkgs) lib;
in
# simple helper
{ inputs, modules } :
let
  mods = with lib; lists.partition isPath modules;
  pathMods = with lib; lists.partition (p: (lib.pathExists (p + "/default.nix")) || lib.hasSuffix ".nix" p) mods.right;
  dirMods = pathMods.right; # import with import-tree
  nixMods = pathMods.wrong; # import directly
  rawMods = mods.wrong;     # merge/eval directly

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
      ++ (import-tree dirMods)
      ++ nixMods;
    }
    # don't forget raw modules;
    ] ++ rawMods)
  )
