# packages/module.nix
# flake-part module to help adding packages
{
  config,
  lib,
  ...
}:
let
  cfg = config.pastry.packages;
in
{

  imports = [
    ./options.nix
    ../lib/default.nix # add support for `perSystem.lib`
  ];

  config = lib.mkIf cfg.enable {
    perSystem =
      args@{
        pkgs,
        lib,
        config,
        ...
      }:
      let
        # bind the function/args
        specialArgs = if lib.isFunction cfg.specialArgs then cfg.specialArgs args else cfg.specialArgs;
          # same packages as `perSystem.packages` in module.nix,
          # but only the ones from `paths` (not tests, etc.)
        pkgsFromPaths = config.lib.genPkgs {
            inherit (cfg) paths;
            args = specialArgs;
          };
        devShell = pkgs.mkShell {
            inputsFrom = lib.attrValues pkgsFromPaths;
          };
      in
      {
        # add the packages paths
        packages = pkgsFromPaths
        # the packages, plus the default if there is one
        // lib.optionalAttrs (cfg.default != null) {
            default =
              if lib.isPath cfg.default then
                pkgs.callPackage cfg.default specialArgs
              else if pkgsFromPaths ? ${cfg.default} then
                pkgsFromPaths.${cfg.default}
              else
                throw "cannot find default package ${toString cfg.default}";
          };

          devShells = {
            dev = devShell;
            default = lib.mkDefault devShell;
          };
      };
  };
}
