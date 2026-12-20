# mpv-subtitle-speech

*[Read in English](README.md)*

Un script para [mpv](https://mpv.io) que lee en voz alta los subtítulos a
medida que aparecen, a través de speech-dispatcher: el sistema de voz que usa
Orca en Linux. Para quien usa lector de pantalla y quiere ver vídeos con
subtítulos (anime, películas en otros idiomas) como permiten algunos
reproductores de Windows con NVDA.

Funciona con cualquier subtítulo que mpv pueda mostrar: archivos `.srt` y
`.ass` junto al vídeo y pistas de subtítulos dentro de él (`.mkv`). La voz,
la velocidad, el tono y el volumen se configuran aparte de los de Orca.

## Requisitos

- **mpv.**
- **speech-dispatcher en marcha**, con `spd-say` en el `PATH`. En un
  escritorio con Orca ya lo está. Compruébalo con `spd-say hola`.

## Instalación

### Home Manager (flake)

```nix
# flake.nix
inputs.mpv-subtitle-speech.url = "github:jpavonabian/mpv-subtitle-speech";
```

```nix
# Configuración de Home Manager
programs.mpv = {
  enable = true;
  scripts = [ inputs.mpv-subtitle-speech.packages.${pkgs.stdenv.hostPlatform.system}.default ];
  scriptOpts.subtitle_speech = {
    module = "espeak-ng";
    language = "es";
    rate = 20;
  };
};
```

`scriptOpts` escribe el archivo de ajustes que se explica más abajo.

### NixOS sin Home Manager

```nix
environment.systemPackages = [
  (pkgs.mpv.override {
    scripts = [ inputs.mpv-subtitle-speech.packages.${pkgs.stdenv.hostPlatform.system}.default ];
  })
];
```

Los ajustes van en `~/.config/mpv/script-opts/subtitle_speech.conf`.

### Cualquier otra distribución

1. Instala mpv y speech-dispatcher desde tu distribución, si no los tienes.
2. Copia el script donde mpv busca los scripts:

   ```bash
   mkdir -p ~/.config/mpv/scripts
   cp subtitle_speech.lua ~/.config/mpv/scripts/
   ```

3. Si quieres, elige la voz, la velocidad y lo demás en
   `~/.config/mpv/script-opts/subtitle_speech.conf` (ver
   [Ajustes](#ajustes)). Sin ese archivo se usa la voz de serie de
   speech-dispatcher. Crea el archivo con tu editor:

   ```bash
   mkdir -p ~/.config/mpv/script-opts
   nano ~/.config/mpv/script-opts/subtitle_speech.conf
   ```

   y escribe los ajustes que quieras, uno por línea, por ejemplo:

   ```
   module=espeak-ng
   language=es
   rate=30
   ```

## Uso

Abre el vídeo con mpv (`mpv video.mkv`, o desde el gestor de archivos) y
elige la pista de subtítulos con `j`. Cada subtítulo se lee al aparecer. La
pista de subtítulos y la de audio se dicen al cambiarlas (por ejemplo
"Subtítulos: español, Carteles y canciones") y al abrir el vídeo, porque mpv
solo las muestra en pantalla.

| Tecla | Qué hace |
|---|---|
| Ctrl+Alt+s | Activar o desactivar la lectura (dice cómo queda) |
| Ctrl+Alt+r | Repetir el subtítulo actual |

Para usar otras teclas, añádelas a `~/.config/mpv/input.conf`:

```
Alt+s script-binding subtitle_speech/toggle
Alt+r script-binding subtitle_speech/repeat
```

Algunas teclas del propio mpv: Espacio pausa, Flecha izquierda / derecha 5
segundos atrás o adelante, Flecha arriba / abajo 1 minuto, `j` siguiente
pista de subtítulos, `9` / `0` volumen, `m` silencio, `q` salir, `Q` salir
recordando por dónde ibas.

## Ajustes

En `~/.config/mpv/script-opts/subtitle_speech.conf`, una línea
`opción=valor` por ajuste. Todos son opcionales.

| Opción | Por defecto | Qué hace |
|---|---|---|
| `enabled` | `yes` | Leer desde el principio (`no`: solo tras Ctrl+Alt+s) |
| `module` | (el de serie) | Módulo de salida de speech-dispatcher: `espeak-ng`, `openevv`… |
| `voice` | (la de serie) | Voz de ese módulo |
| `language` | (el de serie) | Idioma: `es`, `en`… |
| `rate` | `0` | Velocidad, de -100 a 100 |
| `pitch` | `0` | Tono, de -100 a 100 |
| `volume` | `0` | Volumen, de -100 a 100 |
| `interrupt` | `yes` | Un subtítulo nuevo corta el que se está leyendo (`no`: cada uno se lee entero, aunque la voz se quede atrás respecto al vídeo) |
| `announce_tracks` | `yes` | Decir la pista de subtítulos y de audio al cambiarla |
| `spd_say` | `spd-say` | El programa spd-say |

Por ejemplo:

```
module=espeak-ng
language=es
rate=30
```

Para saber los nombres: `spd-say -O` lista los módulos, y
`spd-say -o MÓDULO -L` las voces de uno (por ejemplo
`spd-say -o espeak-ng -L`). Prueba una voz con
`spd-say -o MÓDULO -y VOZ "Hola"`.

Una voz distinta de la de Orca ayuda a distinguir los subtítulos de lo que
dice Orca.

## Conviene saber

- **`interrupt=yes` usa la prioridad "text" de speech-dispatcher**, que
  cancela cualquier mensaje "text" que se esté diciendo, quizá también los
  de Orca. Si un subtítulo corta a Orca y te molesta, pon `interrupt=no`.
- **Los fansubs de anime suelen traer carteles y letras de canciones** como
  líneas de subtítulo aparte; también se leen. Elegir una pista "solo
  diálogos", cuando la hay, lo evita.
- **Un subtítulo que se repite con el mismo texto** (efectos, karaoke) se
  lee una sola vez.

## Cómo contribuir

Las contribuciones son bienvenidas. Cada commit de una pull request tiene que
ir firmado (`git commit -s`), certificando el
[Developer Certificate of Origin](DCO): ver
[CONTRIBUTING.es.md](CONTRIBUTING.es.md).

## Licencia

GPL-3.0 o posterior. Ver [LICENSE](LICENSE).
