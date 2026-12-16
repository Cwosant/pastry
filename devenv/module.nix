# devenv/module.nix
# a flake part module to get devenv to work
{
  inputs,
  ...
}:
{
  config,
  lib,
  ...
}:
let
  # shortcut
  cfg = config.pastry.devenv;
in
{
  imports = [ inputs.devenv.flakeModule ];

  options.pastry.devenv = {
    enable = lib.mkEnableOption "pastry devenv support" // {
      default = true;
    };
    path = lib.mkOption {
      description = "'devenv.nix' path to use";
      type = with lib.types; nullOr path;
      # try to default to the flake root defined globally
      default =
        let
          root = lib.attrByPath [ "pastry" "flake" "root" ] null config;
        in
        if (root != null) && (builtins.pathExists (root + "/devenv.nix")) then
          (root + "/devenv.nix")
        else
          null;
    };
  };

  # enable devenv
  config = lib.mkIf (cfg.enable && cfg.path != null) {
    perSystem = _: {
      devenv.shells.default.imports = [ cfg.path ];
    };
  };
}
