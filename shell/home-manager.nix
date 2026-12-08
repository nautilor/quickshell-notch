# Home Manager module: symlinks the shell to ~/.config/quickshell.
#   imports = [ inputs.quickshell-notch.homeManagerModules.shell ];
#   programs.quickshellNotch.enable = true;
self:
{ config, lib, ... }:
let
  cfg = config.programs.quickshellNotch;
in
{
  options.programs.quickshellNotch = {
    enable = lib.mkEnableOption "the quickshell-notch shell in ~/.config/quickshell";
    path = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      example = "/home/you/src/quickshell-notch";
      description = ''
        Absolute path of a local checkout to link to, so that edits apply without a rebuild.
        When null, the link points to the read-only copy of the flake input in the Nix store.
      '';
    };
  };

  config = lib.mkIf cfg.enable {
    xdg.configFile."quickshell".source =
      if cfg.path == null then self else config.lib.file.mkOutOfStoreSymlink cfg.path;
  };
}
