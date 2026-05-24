{ config, lib, pkgs, ... }:

let
  cfg = config.services.sway-ptt;
  wpctl = "${pkgs.wireplumber}/bin/wpctl";
in
{
  options.services.sway-ptt = {
    enable = lib.mkEnableOption "system-wide push-to-talk for Sway via PipeWire";

    key = lib.mkOption {
      type        = lib.types.str;
      default     = "Mod4+grave";
      example     = "Mod4+space";
      description = ''
        Sway keybinding for PTT, in sway/xkb syntax. Mod4 = Super (Windows key).
        "grave" is the backtick/tilde key. Examples: "Mod4+grave",
        "Ctrl+Shift+m", "F13".
      '';
    };

    mode = lib.mkOption {
      type        = lib.types.enum [ "ptt" "toggle" ];
      default     = "ptt";
      description = ''
        "ptt"    — hold the key to unmute, release to mute (push-to-talk).
        "toggle" — press the key to flip the mute state (push-to-toggle).
      '';
    };

    defaultMuted = lib.mkOption {
      type        = lib.types.bool;
      default     = true;
      description = ''
        Mute the default PipeWire source at sway startup and on every reload.
        Strongly recommended: prevents a hot mic if you forget the binding
        or if a config reload would otherwise leave the mic open.
      '';
    };
  };

  config = lib.mkIf cfg.enable {
    assertions = [{
      assertion = config.wayland.windowManager.sway.enable;
      message   = "services.sway-ptt requires wayland.windowManager.sway.enable = true";
    }];

    wayland.windowManager.sway = {
      config.startup = lib.mkIf cfg.defaultMuted [
        {
          command = "${wpctl} set-mute @DEFAULT_AUDIO_SOURCE@ 1";
          always  = true;
        }
      ];

      # PTT bindings live in extraConfig because home-manager's keybindings
      # attrset has no clean way to pass sway's `--release` flag, which is
      # what makes hold-to-talk work.
      extraConfig =
        if cfg.mode == "ptt" then ''
          bindsym ${cfg.key}           exec ${wpctl} set-mute @DEFAULT_AUDIO_SOURCE@ 0
          bindsym --release ${cfg.key} exec ${wpctl} set-mute @DEFAULT_AUDIO_SOURCE@ 1
        '' else ''
          bindsym ${cfg.key} exec ${wpctl} set-mute @DEFAULT_AUDIO_SOURCE@ toggle
        '';
    };
  };
}
