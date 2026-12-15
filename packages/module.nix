# packages/modules.nix
# flake-part module to help adding packages
{ inputs, ... }: {
  flake.flakeModules.packages =
    {
      config,
      lib,
      ...
    }:
    let
      cfg = config.pastry.packages;
    in
    {
      # add support for `perSystem.lib`
      imports = [
        ../lib/options.nix
        ./devshell.nix
      ];

      options.pastry.packages = {
        enable = lib.mkEnableOption "help add packages" // {
          default = true;
        };
        paths = lib.mkOption {
          description = "list of path of packages to expose as outputs";
          type = with lib.types; listOf path;
          default = [ ];
        };
        default = lib.mkOption {
          description = ''
            name of the derivation or path to make the default derivation.
            if `pastry.packages.paths` contains only one entry, it defaults to it.
          '';
          type = with lib.types; nullOr (either str path);
          default =
            let
              paths = config.pastry.packages.paths;
            in
            if lib.length paths == 1 then builtins.elemAt paths 0 else null;
        };
        specialArgs = lib.mkOption {
          description = "extra args to pass to the `callPackage` for each paths in `pastry.packages.paths`";
          type = with lib.types; either attrs (functionTo attrs);
          default = { };
        };
      };
      config = lib.mkIf cfg.enable {
        perSystem =
          args@{
            pkgs,
            lib,
            ...
          }:
          let
            pkgslib = import ./_lib.nix args;
          in
          {
            # expose our lib
            lib = pkgslib;
            # add the packages paths
            packages =
              let
                specialArgs = if lib.isFunction cfg.specialArgs then cfg.specialArgs args else cfg.specialArgs;
                genpkgs = pkgslib.genPkgs {
                  inherit (cfg) paths;
                  args = specialArgs;
                };
              in
              # add default option
              (lib.mkIf (cfg.default != null) {
                default =
                  if lib.isPath cfg.default then
                    pkgs.callPackage cfg.default specialArgs
                  else if genpkgs ? cfg.default then
                    genpkgs.${cfg.default}
                  else
                    throw "cannot find default package ${cfg.default}";
              })
              # and possibly override with our packages
              // genpkgs;
          };
      };
    };
}
