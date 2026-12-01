{
  lib,
  config,
  ...
}:
{
  imports = [
    ./friendly-snippets.nix
  ];

  options = {
    snippets.enable = lib.mkEnableOption "Enable snippets module";
  };
  config = lib.mkIf config.snippets.enable {
    friendly-snippets.enable = lib.mkDefault true;
  };
}
