# NixOS module for the quickshell-notch login screen.
# From the flake: imports = [ inputs.quickshell-notch.nixosModules.greeter ];  (see README, "Set it up (NixOS)")
# Without the flake: imports = [ ./path/to/quickshell-notch/greeter/nixos.nix ];
# and set  services.quickshellNotchGreeter.src  if the repo is not at ../ (the default).
{ config, lib, pkgs, ... }:
let
  cfg = config.services.quickshellNotchGreeter;
  # the whole repo is copied to the Nix store so the greeter user can read it
  src = builtins.path { path = cfg.src; name = "quickshell-notch"; };
  # look settings shared with the shell, copied from a settings.json when `settingsFile` is set
  shared = [ "hue" "colorscheme" "schemeAccent" "surfaceOpacity" "shellDarkness" "shellLightness" "squareCorners" "monoFont" "monoFontFamily" "textIcons" "tuiUi" "reduceMotion" "use24h" "weatherLocation" "weatherFahrenheit" ];
  fromFile =
    if cfg.settingsFile == null then { }
    else
      let s = builtins.fromJSON (builtins.readFile cfg.settingsFile);
      in lib.filterAttrs (n: _: builtins.elem n shared) s // lib.optionalAttrs (s ? lockLayout) { layout = s.lockLayout; };
  # options left at null do not override the file
  explicit = lib.filterAttrs (_: v: v != null) {
    inherit (cfg) tuiUi textIcons monoFont monoFontFamily reduceMotion shellLightness use24h layout;
  };
  greeterJson = pkgs.writeText "greeter.json" (builtins.toJSON ({
    inherit (cfg) hue user session sessions squareCorners shellDarkness;
    colorscheme = cfg.colorscheme;
    schemeAccent = cfg.schemeAccent;
    # every session NixOS knows about (programs.hyprland, programs.niri, ...) is offered on the login screen
    sessionDirs = [ "${config.services.displayManager.sessionData.desktops}/share" ];
    wallpaper = if cfg.wallpaper == null then "" else "${cfg.wallpaper}";
    avatars = lib.mapAttrs (_: p: "${p}") cfg.avatars;
  } // fromFile // explicit // cfg.extraConfig));
  hyprConf = pkgs.writeText "greeter-hyprland.lua" ''
    hl.config({
      misc = { disable_hyprland_logo = true, disable_splash_rendering = true, force_default_wallpaper = 0 },
      animations = { enabled = false },
    })
    hl.monitor({ output = "", mode = "preferred", position = "auto", scale = "auto" })
    hl.on("hyprland.start", function()
      hl.exec_cmd("sh -c 'QS_GREETER_CONFIG=${greeterJson} ${pkgs.quickshell}/bin/quickshell -p ${src}/greeter.qml; ${pkgs.hyprland}/bin/hyprctl dispatch \"hl.dsp.exit()\"'")
    end)
  '';
in
{
  options.services.quickshellNotchGreeter = {
    enable = lib.mkEnableOption "the quickshell-notch greetd login screen";
    src = lib.mkOption { type = lib.types.path; default = ../.; description = "Path of the quickshell-notch repository."; };
    wallpaper = lib.mkOption { type = lib.types.nullOr lib.types.path; default = null; description = "Background image."; };
    avatars = lib.mkOption { type = lib.types.attrsOf lib.types.path; default = { }; description = "Picture per user name, e.g. { alice = ./profile.png; }."; };
    hue = lib.mkOption { type = lib.types.float; default = 0.53; description = "Accent hue, 0 to 1."; };
    colorscheme = lib.mkOption { type = lib.types.str; default = ""; example = "tokyo-night"; description = "Colour scheme id (file name in colorschemes/ without .json). Empty: use hue."; };
    schemeAccent = lib.mkOption { type = lib.types.str; default = ""; example = "#bb9af7"; description = "Accent hex picked from the scheme's colours. Empty: the scheme's primary."; };
    squareCorners = lib.mkOption { type = lib.types.bool; default = false; description = "Disable every border radius."; };
    shellDarkness = lib.mkOption { type = lib.types.float; default = 0.5; description = "How far the surfaces are darkened toward black, 0 to 0.9."; };
    settingsFile = lib.mkOption {
      type = lib.types.nullOr lib.types.path;
      default = null;
      example = lib.literalExpression "./quickshell-notch/settings.json";
      description = ''
        A copy of the shell's settings.json. Its look settings (hue, colorscheme, schemeAccent, shellDarkness,
        shellLightness, squareCorners, monoFont, monoFontFamily, textIcons, tuiUi, reduceMotion, use24h, weather*)
        and its lockLayout (the lock screen elements) are used for the login screen. They override the options
        below that have a default; options set to a value (not null) override the file.
      '';
    };
    tuiUi = lib.mkOption { type = lib.types.nullOr lib.types.bool; default = null; description = "Terminal look: boxed login prompt, status line, mono text."; };
    textIcons = lib.mkOption { type = lib.types.nullOr lib.types.bool; default = null; description = "Icons drawn as short text."; };
    monoFont = lib.mkOption { type = lib.types.nullOr lib.types.bool; default = null; description = "Monospace font for all text."; };
    monoFontFamily = lib.mkOption { type = lib.types.nullOr lib.types.str; default = null; example = "Terminess Nerd Font Mono"; description = "Monospace family; install it with `fonts`."; };
    reduceMotion = lib.mkOption { type = lib.types.nullOr lib.types.bool; default = null; description = "No bounce, fades or cursor blink."; };
    shellLightness = lib.mkOption { type = lib.types.nullOr lib.types.float; default = null; description = "How far the surfaces are lightened toward white, 0 to 0.9."; };
    use24h = lib.mkOption { type = lib.types.nullOr lib.types.bool; default = null; description = "24-hour clock."; };
    layout = lib.mkOption {
      type = lib.types.nullOr (lib.types.attrsOf lib.types.anything);
      default = null;
      example = lib.literalExpression ''{ clock = { on = true; x = 6; y = 7; style = "stacked"; }; auth = { x = 18; y = 6.5; style = "minimal"; }; }'';
      description = "Lock screen elements (clock, auth, weather, media, events), same shape as lockLayout in settings.json. Null: the default layout.";
    };
    fonts = lib.mkOption {
      type = lib.types.listOf lib.types.package;
      default = [ ];
      example = lib.literalExpression "[ pkgs.nerd-fonts.terminess-ttf ]";
      description = "Extra fonts for the login screen, e.g. the one named by monoFontFamily. The greeter user cannot see fonts in your home folder.";
    };
    extraConfig = lib.mkOption {
      type = lib.types.attrsOf lib.types.anything;
      default = { };
      description = "Any other greeter.json key, merged last.";
    };
    user = lib.mkOption { type = lib.types.str; default = ""; description = "User selected at first start."; };
    session = lib.mkOption { type = lib.types.str; default = "Hyprland"; description = "Session name selected at first start."; };
    sessions = lib.mkOption {
      type = lib.types.listOf (lib.types.attrsOf lib.types.str);
      default = [ ];
      description = "Fixed session list, e.g. [ { name = \"Niri\"; command = \"niri-session\"; } ]. Empty: every installed session.";
    };
  };

  config = lib.mkIf cfg.enable {
    programs.hyprland.enable = true;   # provides the Hyprland session and binary

    services.greetd = {
      enable = true;
      settings.default_session = {
        user = "greeter";
        # no shader cache: the greeter user has no writable home and Mesa would only complain about it
        command = "${pkgs.coreutils}/bin/env MESA_SHADER_CACHE_DISABLE=true ${pkgs.hyprland}/bin/start-hyprland -- --config ${hyprConf}";
      };
    };

    # remembers the last user and session
    systemd.tmpfiles.rules = [ "d /var/cache/quickshell-notch 0755 greeter greeter -" ];

    # the text and icons use this font
    fonts.packages = [ pkgs.nerd-fonts.jetbrains-mono ] ++ lib.optional (pkgs ? departure-mono) pkgs.departure-mono ++ cfg.fonts;
  };
}
