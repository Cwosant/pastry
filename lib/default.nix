# lib/default.nix
# entrypoint : do imports
args :
{
  # self use
  imports = [ ./options.nix ./module.nix ];

  # expose options for consumer
  flake.flakeModules.lib = _ : {
      imports = [ ./options.nix ];
  };
}
