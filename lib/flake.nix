# helper library for flake part
# avoid writing endlessly the same glue code
# called with flake inputs (outputs.nix) or with module args (import-tree).
# no `{ ... }` pattern : the module system would require every named argument.
args:
let
  outer = args.inputs or args;
  inherit (outer)
    self
    flake-parts
    import-tree
    nixpkgs
    ;
  inherit (nixpkgs) lib;
in
{
  flake.lib = {
    # helper that replaces `flake-parts.lib.mkFlake`
    # it already imports the pastry modules so you don't have to
    # arguments :
    #   - inputs : your flake inputs
    #   - modules: your flake modules (either paths or raw flake modules)
    mkFlake =
      {
        inputs,
        modules,
        importPastry ? true,
      }:
      let
        # split the modules
        mods = with lib; lists.partition isPath modules;
        pathMods =
          with lib;
          lists.partition (p: (lib.pathExists (p + "/default.nix")) || lib.hasSuffix ".nix" p) mods.right;
        dirMods = pathMods.right; # import with import-tree
        nixMods = pathMods.wrong; # import directly
        rawMods = mods.wrong; # merge/eval directly
      in
      flake-parts.lib.mkFlake { inputs = outer // inputs; } {
        # import this flake and your modules
        imports =
          lib.optionals importPastry (builtins.attrValues self.flakeModules)
          ++ [
            flake-parts.flakeModules.flakeModules
            (import-tree dirMods)
          ]
          ++ nixMods;

        config = lib.mkMerge (
          [
            {
              # default to most common systems. avoid having all
              # linux architectures and freebsd support by default
              # we could replace by "lib.systems.flakeExposed"
              # if we wanted to slow down evaluation of flake show
              systems = [
                "x86_64-linux"
                "aarch64-darwin"
              ];
            }
          ]
          ++
            # don't forget raw modules
            rawMods
        );

      };

    # shim builder for flake-compat usage
    compat =
      args@{ src, ... }:
      let
        lockFile = builtins.fromJSON (builtins.readFile ../flake.lock);
        flake-compat-node = lockFile.nodes.${lockFile.nodes.root.inputs.flake-compat};
        flake-compat = builtins.fetchTarball {
          inherit (flake-compat-node.locked) url;
          sha256 = flake-compat-node.locked.narHash;
        };
      in
      import flake-compat args;
  };
}
