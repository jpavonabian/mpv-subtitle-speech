# mpv-subtitle-speech

*[Leer en español](README.es.md)*

An [mpv](https://mpv.io) script that speaks the subtitles as they appear,
through speech-dispatcher: the speech system Orca uses on Linux. For screen
reader users who want to watch subtitled videos (anime, films in other
languages) the way some Windows players allow with NVDA.

It works with every subtitle mpv can show: `.srt` and `.ass` files next to
the video and subtitle tracks inside it (`.mkv`). The voice, rate, pitch and
volume are configurable, independently of Orca's.

## Requirements

- **mpv.**
- **speech-dispatcher running**, with `spd-say` in the `PATH`. On a desktop
  with Orca it already is. Check with `spd-say hello`.

## Installation

### Home Manager (flake)

```nix
# flake.nix
inputs.mpv-subtitle-speech.url = "github:jpavonabian/mpv-subtitle-speech";
```

```nix
# Home Manager configuration
programs.mpv = {
  enable = true;
  scripts = [ inputs.mpv-subtitle-speech.packages.${pkgs.stdenv.hostPlatform.system}.default ];
  scriptOpts.subtitle_speech = {
    module = "espeak-ng";
    language = "en";
    rate = 20;
  };
};
```

`scriptOpts` writes the settings file described below.

### NixOS without Home Manager

```nix
environment.systemPackages = [
  (pkgs.mpv.override {
    scripts = [ inputs.mpv-subtitle-speech.packages.${pkgs.stdenv.hostPlatform.system}.default ];
  })
];
```

The settings go in `~/.config/mpv/script-opts/subtitle_speech.conf`.

### Any other distribution

1. Install mpv and speech-dispatcher from your distribution, if they are not
   there yet.
2. Copy the script where mpv loads scripts from:

   ```bash
   mkdir -p ~/.config/mpv/scripts
   cp subtitle_speech.lua ~/.config/mpv/scripts/
   ```

3. Optionally, choose the voice, rate and the rest in
   `~/.config/mpv/script-opts/subtitle_speech.conf` (see
   [Settings](#settings)). Without it, speech-dispatcher's default voice is
   used. Create the file with your editor:

   ```bash
   mkdir -p ~/.config/mpv/script-opts
   nano ~/.config/mpv/script-opts/subtitle_speech.conf
   ```

   and write the settings you want, one per line, for example:

   ```
   module=espeak-ng
   language=en
   rate=30
   ```

## Use

Open the video with mpv (`mpv video.mkv`, or from the file manager) and
choose the subtitle track with `j`. Each subtitle is spoken as it appears.
The subtitle and audio tracks are said when they change (for example
"Subtitles: Spanish, Signs and songs"), and when the video opens, since mpv
only shows them on screen.

| Key | What it does |
|---|---|
| Ctrl+Alt+s | Subtitle speech on or off (it says which) |
| Ctrl+Alt+r | Say the current subtitle again |

To use other keys, add them to `~/.config/mpv/input.conf`:

```
Alt+s script-binding subtitle_speech/toggle
Alt+r script-binding subtitle_speech/repeat
```

Some of mpv's own keys: Space pause, Left / Right 5 seconds back or
forward, Up / Down 1 minute, `j` next subtitle track, `9` / `0` volume, `m`
mute, `q` quit, `Q` quit and remember the position.

## Settings

In `~/.config/mpv/script-opts/subtitle_speech.conf`, one `option=value` per
line. All are optional.

| Option | Default | What it does |
|---|---|---|
| `enabled` | `yes` | Speak from the start (`no`: only after Ctrl+Alt+s) |
| `module` | (default) | speech-dispatcher output module: `espeak-ng`, `openevv`… |
| `voice` | (default) | Voice of that module |
| `language` | (default) | Language: `en`, `es`… |
| `rate` | `0` | Rate, from -100 to 100 |
| `pitch` | `0` | Pitch, from -100 to 100 |
| `volume` | `0` | Volume, from -100 to 100 |
| `interrupt` | `yes` | A new subtitle cuts the one being spoken (`no`: each one is spoken to the end, even if speech falls behind the video) |
| `announce_tracks` | `yes` | Say the subtitle and audio track when it changes |
| `spd_say` | `spd-say` | The spd-say program |

For example:

```
module=espeak-ng
language=en
rate=30
```

To find the names: `spd-say -O` lists the modules, and `spd-say -o MODULE -L`
the voices of one (for example `spd-say -o espeak-ng -L`). Try a voice with
`spd-say -o MODULE -y VOICE "Hello"`.

A different voice from Orca's makes it easy to tell subtitles from Orca
apart.

## Good to know

- **`interrupt=yes` uses speech-dispatcher's "text" priority**, which cancels
  any "text" message being spoken, possibly Orca's too. If a subtitle cuts
  Orca off and that bothers you, set `interrupt=no`.
- **Anime fansubs often include signs and song lyrics** as extra subtitle
  lines; they are spoken too. Choosing a "dialogue only" track, when there is
  one, avoids that.
- **A subtitle repeated with the same text** (effects, karaoke) is spoken
  once.

## Contributing

Contributions are welcome. Every commit of a pull request must be signed off
(`git commit -s`), certifying the [Developer Certificate of Origin](DCO): see
[CONTRIBUTING.md](CONTRIBUTING.md).

## Licence

GPL-3.0-or-later. See [LICENSE](LICENSE).
