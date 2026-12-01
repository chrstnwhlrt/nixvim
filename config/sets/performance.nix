{
  lib,
  config,
  ...
}:
{
  options = {
    perf.enable = lib.mkEnableOption "Enable performance module";
  };
  config = lib.mkIf config.perf.enable {
    # vim.loader caches where each Lua module lives instead of scanning the
    # runtimepath on every require() (measured: ~8 ms faster startup).
    luaLoader.enable = true;

    # Lazy-loading provider for the few plugins that are only needed on a
    # command, key or filetype (diffview, render-markdown, harpoon). Only
    # plugins nothing else require()s are lazy: a not-yet-loaded plugin is
    # invisible to require().
    plugins.lz-n.enable = true;

    # No plugin in this config is a remote plugin, so the Python and Ruby
    # provider hosts (and their interpreters in the closure) go unused.
    withPython3 = false;
    withRuby = false;

    performance = {
      byteCompileLua = {
        enable = true;
        configs = true;
        initLua = true;
        nvimRuntime = true;
        plugins = true;
      };
      combinePlugins.enable = false;
    };
  };
}
