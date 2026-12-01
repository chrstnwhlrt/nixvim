{ lib, config, ... }:
{
  options = {
    colorizer.enable = lib.mkEnableOption "Enable nvim-colorizer module";
  };
  config = lib.mkIf config.colorizer.enable {

    plugins.colorizer = {
      enable = true;
      # Colour codes (#rrggbb, rgb(), ...) only, not CSS colour names: names
      # also lit up words like `red` or `Blue` in code and comments, and the
      # name tables cost ~4 ms at every startup.
      settings.user_default_options.names = false;
    };
  };
}
