# fmt/options.nix
{
  inputs,
  ...
}:
let
  inherit (inputs.nixpkgs) lib;
in
{
  options.pastry.fmt = with lib; {
    enable = mkEnableOption "pastry auto format";
    extraConfig = mkOption {
      description = "treefmt per system config";
      type = types.deferredModule;
      default = { };
    };
    flake = mkOption {
      description = "flake path to automate reading from nixConfig";
      type = with types; nullOr (either path str);
      # try to default to the flake root defined globally
      default =
        let
          root = attrByPath [ "pastry" "flake" "root" ] null config;
        in
        if root != null then (root + "/flake.nix") else null;
    };
  };
}
