{ config, ... }:
let
  cfg = config.pastry.gitHooks;
in
{
  perSystem =
    {
      pkgs,
      lib,
      system,
      ...
    }:
    {
      pre-commit.settings.hooks = lib.mkIf cfg.enable {
        nixpkgs-fmt.enable = true;
        # TODO :
        update-flake = {
          enable = cfg.updateFlake.enable;
          name = "update-flake";
          description = "Run MyTool on all files in the project";
          files = "\\.mtl$";
          entry = "${lib.getExe pkgs.nix} update";
        };
      };
    };
}
