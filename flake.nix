{
  description = "System-wide push-to-talk for Sway via PipeWire/WirePlumber";

  outputs = { self, ... }: {
    # Home Manager module — adds the PTT keybindings + startup mute to sway.
    # Usage (in your flake's home-manager imports):
    #   imports = [ sway-ptt.homeManagerModules.default ];
    #   services.sway-ptt.enable = true;
    homeManagerModules.default = import ./modules/home-manager.nix;
    homeManagerModules.sway-ptt = self.homeManagerModules.default;

    # NixOS module — turns on PipeWire + WirePlumber + rtkit, which the
    # PTT module relies on (wpctl talks to wireplumber).
    # Usage (in your nixos configuration imports):
    #   imports = [ sway-ptt.nixosModules.default ];
    #   services.sway-ptt.enable = true;
    nixosModules.default = import ./modules/nixos.nix;
    nixosModules.sway-ptt = self.nixosModules.default;
  };
}
