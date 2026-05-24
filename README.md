# sway-ptt

System-wide push-to-talk for [Sway](https://swaywm.org/) on NixOS, gated at the
PipeWire layer so **every app** (Discord, Vesktop, OBS, browser calls, games)
sees the mic mute/unmute identically. No per-app PTT setup required — in fact,
app-side PTT should be turned **off** and replaced with voice-activity mode;
the OS-level mute does the gating.

Default binding: hold **Super + `** (backtick) to talk, release to mute.
Mic boots muted at login and re-mutes on every `swaymsg reload`.

## What it does

- Binds a key (default `Mod4+grave`) to flip the PipeWire default source mute,
  using `wpctl` from WirePlumber.
- In `ptt` mode (default): press = unmute, release = re-mute.
- In `toggle` mode: each press flips the mute state.
- Starts the mic muted at sway startup, optionally.

## Install

In your flake's `inputs`:

```nix
{
  inputs.sway-ptt.url = "github:YOUR-FORK/sway-ptt";
  # or, for local dev: inputs.sway-ptt.url = "path:/home/you/dotfiles/sway-ptt";
}
```

### NixOS side (enables PipeWire + WirePlumber)

```nix
{
  imports = [ inputs.sway-ptt.nixosModules.default ];
  services.sway-ptt.enable = true;
}
```

Skip this if you've already got PipeWire/WirePlumber configured.

### Home Manager side (the actual PTT)

```nix
{
  imports = [ inputs.sway-ptt.homeManagerModules.default ];

  wayland.windowManager.sway.enable = true;   # required

  services.sway-ptt = {
    enable       = true;
    key          = "Mod4+grave";   # Super + backtick
    mode         = "ptt";          # or "toggle"
    defaultMuted = true;
  };
}
```

## Options

| Option         | Type                 | Default       | Description |
|---             |---                   |---            |---|
| `enable`       | bool                 | `false`       | Turn the module on. |
| `key`          | str                  | `"Mod4+grave"`| Sway keybinding. `Mod4` = Super. |
| `mode`         | `"ptt"` \| `"toggle"`| `"ptt"`       | Hold-to-talk vs press-to-toggle. |
| `defaultMuted` | bool                 | `true`        | Mute the mic at sway startup/reload. |

## How it works

`wpctl set-mute @DEFAULT_AUDIO_SOURCE@ {0,1,toggle}` flips the *PipeWire*
source mute, not an application-level PTT. So Discord, OBS, browser calls,
and any other client of the default mic all see the mute change at once.

The `--release` flag on the second `bindsym` is what makes hold-to-talk work
— sway fires the bound command when the key comes up.

## Requirements

- Sway (Wayland)
- PipeWire + WirePlumber (the NixOS module enables this for you)
- Home Manager for the sway module

## Gotchas

- **Turn off app-side PTT** in Discord/Vesktop/etc. and use voice-activity
  mode. The OS-level mute is what gates audio. Mixing both modes leads to
  confusion ("why am I muted when I'm holding the key?").
- The startup mute requires `services.sway-ptt.defaultMuted = true` *and*
  the sway home-manager startup list to be respected by your sway setup.
- If `wpctl` reports no default source, the bindings are no-ops — check
  `wpctl status` and set a default source first.
