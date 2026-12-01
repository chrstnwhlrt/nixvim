{ lib, config, pkgs, ... }:
{
  options = {
    diffview.enable = lib.mkEnableOption "Enable diffview module";
  };
  config = lib.mkIf config.diffview.enable {
    plugins.diffview = {
      enable = true;
      # Upstream sindrets/diffview.nvim has been unmaintained since
      # 2024-08; use the actively maintained drop-in fork instead (same
      # lua module name, so nixvim's setup call keeps working). nixpkgs
      # packages its tagged releases, so `nix flake update` keeps it
      # current without a hand-maintained pin.
      package = pkgs.vimPlugins.diffview-plus-nvim;
      # Loaded on its first :Diffview* command (~8 ms less at startup).
      lazyLoad.settings.cmd = [
        "DiffviewClose"
        "DiffviewDiffDirs"
        "DiffviewDiffFiles"
        "DiffviewFileHistory"
        "DiffviewFocusFiles"
        "DiffviewLog"
        "DiffviewMergeFiles"
        "DiffviewOpen"
        "DiffviewRefresh"
        "DiffviewToggle"
        "DiffviewToggleFiles"
        "DiffviewWorktreeOverview"
      ];
    };
  };
}
