{ lib, ... }:
{
  # Import all your configuration modules here
  imports = [
    ./bufferlines
    ./colorschemes
    ./completion
    ./dap
    ./git
    ./keys.nix
    ./languages
    ./lsp
    ./sets
    ./snippets
    ./statusline
    ./ui
    ./utils
  ];

  bufferlines.enable = lib.mkDefault true;
  colorschemes.enable = lib.mkDefault true;
  completion.enable = lib.mkDefault true;
  dap.enable = lib.mkDefault true;
  git.enable = lib.mkDefault true;
  keys.enable = lib.mkDefault true;
  languages.enable = lib.mkDefault true;
  lsp.enable = lib.mkDefault true;
  sets.enable = lib.mkDefault true;
  snippets.enable = lib.mkDefault true;
  statusline.enable = lib.mkDefault true;
  ui.enable = lib.mkDefault true;
  utils.enable = lib.mkDefault true;

  # nixvim's main branch tracks nixos-unstable, but keeps reporting the
  # previous release number for a while after a NixOS release branches
  # off (nixvim main "26.11" vs. nixos-unstable "27.05" in Dec 2026).
  # The check would warn on every build although both are the matching
  # unstable heads.
  version.enableNixpkgsReleaseCheck = false;
}
