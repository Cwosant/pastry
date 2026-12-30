# cache/module.nix
# flake-part module to expose the substituters
{ config, lib, ... }:
let
  # shortcut
  cfg = config.pastry.cache;
  # read cache from nixConfig
  readCache =
    flake:
    let
      nixConf = (import flake).nixConfig;
    in
    lib.zipListsWith (a: b: {
      url = a;
      publicKey = b;
    }) nixConf.extra-substituters nixConf.extra-trusted-public-keys;
in
{
  # it will be deduplicated
  imports = [
    ./options.nix
    ../lib/options.nix
  ];
  config = lib.mkIf cfg.enable {
    flake = {
      lib = {
        inherit readCache;
      };
      # only expose the substituters
      cache = cfg.substituters;
    };
    pastry.cache.substituters = lib.mkIf (cfg.flake != null) (readCache cfg.flake);
  };
}
