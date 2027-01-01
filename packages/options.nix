{ inputs, config, ... }:
let
  inherit (inputs.nixpkgs) lib;
in
{
  options.pastry.packages = {
    enable = lib.mkEnableOption "help add packages";

    devShell = lib.mkEnableOption "add a shell from packages" // {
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
}
