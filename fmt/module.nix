# fmt/module.nix
# flake-part module to specify how to format the repository
{
  inputs,
  config,
  lib,
  ...
}:
let
cfg = config.pastry.fmt;

treefmt = {
  # set it from our option
  projectRootFile = cfg.flake;
  # default treefmt config
  programs = {
      autocorrect.enable = true;
      nixfmt.enable = true;
      statix.enable = true;
      deadnix = {
        enable = false;
        no-lambda-arg = false;
        no-lambda-pattern-names = true;
        no-underscore = true;
      };
      # default to false, because it causes double formatting
      # TODO : find a workaround to avoid breaking checks
      alejandra.enable = false;
  };
} // cfg.extraConfig;
in
{
  imports = [./options.nix]; # will be dedup
  config = lib.mkIf cfg.enable {
    perSystem =
        {
          pkgs,
          lib,
          ...
        }:
        {
          inherit treefmt;
          # add the formatter as a package
          packages =
            let
              pkg = inputs.treefmt-nix.lib.mkWrapper pkgs treefmt;
            in
            lib.mkIf (lib.meta.availableOn pkgs.stdenvNoCC.hostPlatform.system pkg) {
              fmt = pkg;
            };
        };
  };
}
