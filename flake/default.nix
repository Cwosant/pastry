# flake/default.nix
# expose our flake tooling
{ inputs, ... }:
{
  imports = [ ./module.nix ./options.nix];
  flake.flakeModules.flake = _ : { imports = [./module.nix ./options.nix]; };
}
