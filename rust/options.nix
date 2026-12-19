# options for rust flake parts module
{
  inputs,
  lib,
  ...
}:
{
  options.pastry.rust = {
    enable = lib.mkEnableOption "rust simplified support";
  };
}
