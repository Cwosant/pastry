# flake part module for pre-commit
# TODO : implement
{
  inputs,
  ...
}:
let
  imports = [
    inputs.git-hooks-nix.flakeModule
    ./module.nix
    ./options.nix
  ];
in
{
  inherit imports;
  flake.flakeModules.hooks = _: { inherit imports; };
}
