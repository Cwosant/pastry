# cache/default.nix
# expose the flake module and import it ourselves
_: {
  imports = [ ./module.nix ];
  flake.flakeModules.cache = ./module.nix;
}
