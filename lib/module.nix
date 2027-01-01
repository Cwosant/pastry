# lib.nix
# flake part module for exposing helper functions,
# often used patterns, and other shortcuts
{
  inputs,
  ...
}:
let
  # reuse
  inherit (inputs.nixpkgs) lib;

  # shortcut
  itree = inputs.import-tree;

  # same logic is used by import-tree
  isPrivate = path: builtins.match "^[. _].*" (builtins.toString path) != null;

  # TODO : simplify :
  filterDir =
    dir: filter:
    map (p : dir + "/${p}")
    (builtins.attrNames
    # we filter with dir to filter a path, not a string
    (lib.filterAttrs (n: t: filter (dir + "/${n}") t)
    (builtins.readDir dir)));

  # base filter
  dirFilter = n: t: t == "directory" && !isPrivate n;

  # list all non-private directories
  listDir = dir: filterDir dir dirFilter;

  listDirDefault =
      dir:
      filterDir dir (n: t: (dirFilter n t) && lib.pathExists (n + "/default.nix"));

  # get the name of a nix module
  modName = modPath: lib.unsafeDiscardStringContext (lib.removeSuffix ".nix" (baseNameOf modPath));
in
{
  flake.lib = {
    # avoid recursivity, expose directly
    inherit isPrivate listDir listDirDefault filterDir modName;

    # get all nix packages/modules in a directory
    # import-tree needs real paths, so root should be a path
    listNixPkgs = root: lib.flatten (map (d: itree.leaves (root + "/${d}")) (listDir root));

    # list all child packages in a directory that are not the directory default
    listImportChildren = dir: lib.filter (f: f != dir + "/default.nix") (itree.leaves dir);

    # generate an attributeSet of the form :
    # {
    #   xxxx = ./yyyyy/xxxx.nix;
    # }
    genModAttr =
      dir: builtins.listToAttrs (map (x: lib.nameValuePair (modName x) x) (itree.leaves dir));

    # importApply all leaves in a directory
    # with a function that takes a path.
    importApplyLeaves =
      {
        func,
        dir,
      }:
      map (x: lib.modules.importApply x (func x)) (itree.leaves dir);
  };


    perSystem = {pkgs, ...} :
    {
      lib = rec {
      # make an attributeSet of packages by callPackage paths
      genPkgs =
      {
        paths,
        args ? { },
      }:
      # turn into an attrset
      lib.genAttrs'
      # filter available (maybe remove the parameter)
      (builtins.filter (p: lib.meta.availableOn pkgs.stdenv.hostPlatform p)
        # import packages
        (map (x: pkgs.callPackage x args) paths)
      )
      (p: lib.nameValuePair (lib.getName p) p);

      # check if supported on platform
      isSupported = pkg: lib.meta.availableOn pkgs.stdenvNoCC.hostPlatform.system pkg;

      # filter, used in perSystem for packages
      filterPkgs = pkgsAttrs: lib.filterAttrs (_: isSupported) pkgsAttrs;
    };
    };
}
