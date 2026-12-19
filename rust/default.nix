# flake part module for rust
# TODO : implement
{
  inputs,
  ...
}:
{
  # dogfooding
  imports = [ ./shell.nix ./options.nix ];
  pastry.rust.enable = true;

  # expose for others :
  flake.flakeModules.rust = {
    config,
    lib,
    ...
  }: {
    imports = [ ./shell.nix ./options.nix ];
    # TODO add things here
    config = lib.mkIf config.pastry.rust.enable { };
  };
}
