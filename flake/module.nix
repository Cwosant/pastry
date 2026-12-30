inputs :
{
# add our options as import
imports = [ ./options.nix ];

 # provide lib functions
 flake.lib = {
   compat = import ./_compat.nix;
   mkFlake = import ./_mkflake.nix inputs;
 };
}
