# hooks/options.nix
{ lib, inputs, ... }: {
  options.pastry.gitHooks = with lib; {
    enable = mkEnableOption "installable git hooks";
    # TODO : move to perSystem option :
    # with perSystem, we could define what package to use for nix
    updateFlake = {
      enable = mkEnableOption "update flake locks before commit";
    };
    # TODO :
    # perSystem = inputs.flake-parts.lib.mkPerSystemOption {
    #  options = {
    #    lib = libOption;
    #  };
  };
}
