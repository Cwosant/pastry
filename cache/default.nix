# lib/default.nix
# entrypoint : do imports
{
  inputs,
  self,
  ...
}:
{
  imports = [ ./options.nix ];
  # expose as a flake module for consumers
  flake.flakeModules.cache =
    {
      config,
      lib,
      ...
    }:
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
      imports = [
        ./options.nix
        ./module.nix
        ../lib/options.nix
      ];
}
