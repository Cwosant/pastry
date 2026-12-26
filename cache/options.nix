# cache/options.nix
# declare the option so we can merge flake.lib
{ inputs, ... }:
let
  # use the nixpkgs lib;
  inherit (inputs.nixpkgs) lib;

  # reuse option types for both ourselves and flake module
  cacheOption =
    with lib;
    mkOption {
      description = "Optional URL and public key configuration";
      type =
        with types;
        listOf (submodule {
          options = {
            url = lib.mkOption {
              description = "cache url";
              type = lib.types.str;
            };
            publicKey = lib.mkOption {
              description = "cache public key";
              type = lib.types.str;
            };
          };
        });
      default = null;
    };
in
{
  options.pastry.cache = {
    enable = lib.mkEnableOption "pastry cache support";
    flake = lib.mkOption {
      description = "flake path to automate reading from nixConfig";
      type = with lib.types; nullOr path;
      # try to default to the flake root defined globally
      default =
        let
          root = lib.attrByPath [ "pastry" "flake" "root" ] null config;
        in
        if root != null then (root + "/flake.nix") else null;
    };
    substituters = cacheOption;
  };
}
