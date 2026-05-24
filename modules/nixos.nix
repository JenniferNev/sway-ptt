{ config, lib, ... }:

let
  cfg = config.services.sway-ptt;
in
{
  options.services.sway-ptt = {
    enable = lib.mkEnableOption ''
      the PipeWire + WirePlumber stack required by sway-ptt. Enabling this
      turns on services.pipewire (with ALSA + 32-bit ALSA + pulse-compat +
      wireplumber) and security.rtkit so the audio thread can get realtime
      priority. Disables services.pulseaudio so the two don't fight.
    '';
  };

  config = lib.mkIf cfg.enable {
    security.rtkit.enable = true;

    services.pipewire = {
      enable             = true;
      alsa.enable        = true;
      alsa.support32Bit  = true;
      pulse.enable       = true;
      wireplumber.enable = true;
    };

    services.pulseaudio.enable = lib.mkDefault false;
  };
}
