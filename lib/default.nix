# lib/default.nix
# all of our helping functions.
# module : add options for consumer
args: {
  # import all of our implementations
  imports = [
    ./flake.nix
    ./functions.nix
    ./options.nix
    ./persystem.nix
  ];

  # expose options for consumer
  flake.flakeModules.lib = _: {
    imports = [ ./options.nix ];
  };
}
