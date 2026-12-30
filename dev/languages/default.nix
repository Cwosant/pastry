{inputs, self, ...} :
{pkgs, ...} :
let
  languages = self.lib.listImportChildren ./.;
in
