# what to include for outputs
# TODO : move away from a flake-part module and instead
# write something that could be exposed as a non-flake output
{ self, inputs, ... }:
let
  fullName = "all";
in {
  imports = [
    inputs.flake-parts.flakeModules.flakeModules
    ./devenv
    ./cache
    ./flake
    ./fmt
    ./hooks
    ./lib
    ./packages
    ./rust
  ];
  # expose all the modules at once
  # flake.flakeModules.${fullName} = _ : {
  #    imports = with builtins; attrValues (removeAttrs self.flakeModules [fullName]);
  #  };
}
