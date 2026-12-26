# cache/options.nix
# declare the option so we can merge flake.lib
{ inputs, config, ... }:
let
  inherit (inputs.nixpkgs) lib;
  cfg = config.pastry.cache;
in
{
  # it will be deduplicated;
  import [./options.nix];
  config = lib.mkIf cfg.enable {
   flake = {
     lib = {
       inherit readCache;
     };
     # only expose the substituters
     cache = cfg.substituters;
   };
   pastry.cache.substituters = if (cfg.flake != null) then readCache cfg.flake else lib.mkDefault [ ];
 };
}
