# CyberDoom — neon cyberpunk overhaul for Freedoom (GZDoom)

**Website:** https://jorditorresribas.github.io/cyberdoom/ · **Download:** [latest release](https://github.com/jorditorresribas/cyberdoom/releases/latest)

A visual + audio overhaul mod that turns [Freedoom](https://freedoom.github.io/) into a neon, cyan/magenta cyberpunk night — running locked at 60 fps on a 2015 MacBook Pro.

| Original Freedoom | CyberDoom |
|---|---|
| ![original](screenshots/00_original_freedoom.jpg) | ![ingame](screenshots/03_ingame_map07.jpg) |
| ![title](screenshots/01_title.jpg) | ![menu](screenshots/02_main_menu.jpg) |
| ![plasma](screenshots/04_plasma_neon_light.jpg) | ![sky](screenshots/05_night_sky.jpg) |

## Features

- **Neon post-process shader** (GLSL): warm surfaces → magenta, cool/metal → cyan, indigo shadows, neon edge accents, sharpening, cinematic vignette and contrast curve.
- **Per-sector neon lighting** (ZScript): each room tinted cyan / magenta / violet with navy distance fog.
- **Neon dynamic lights**: projectiles, explosions, lamps and torches remapped to a pink / cyan / violet palette.
- **Modern HUD**: segmented health/armor bars, big glowing numbers, ammo reserves and keys, minimal crosshair — Rajdhani typeface rendered crisp at native resolution.
- **Neon menus**: custom main menu items with glow and animated selection bar, neon skill menu, neon option colours, blurred dark background.
- **New title, intermission screen and night-city skies**, derived from Freedoom art (widescreen 16:10).
- **12 synthwave / darksynth tracks** (AI-generated with MusicGen) mapped to all 32 levels, title and intermission.
- Console settings: `cyber_pp 0/1` (shader on/off), `cyber_quality 0/1/2`, `cyber_reflect 0/1/2` (wet reflective floors, costly).

## How to play

1. Install **GZDoom 4.14.x** (https://zdoom.org/downloads).
2. Download **Freedoom 0.13** and put `freedoom2.wad` (and/or `freedoom1.wad`) in `wads/`.
3. Build and launch:
   ```sh
   ./build.sh                                    # packs mod/ into cyberdoom.pk3
   GZDOOM=/path/to/gzdoom ./jugar.sh             # macOS: or place GZDoom.app next to jugar.sh
   ```
   Or load the pk3 manually: `gzdoom -iwad freedoom2.wad -file cyberdoom.pk3`, then apply `config/recommended.cfg` once with `exec config/recommended.cfg` in the console.

Recommended settings (`config/recommended.cfg`): bloom, FXAA, xBRZ texture upscaling, light shadowmaps, fullscreen at 50 % render scale + vsync (60 fps on modest GPUs). Raise `vid_scalefactor` on stronger hardware.

## Repository layout

```
mod/            mod sources → packed into cyberdoom.pk3
  shaders/      post-process GLSL shader
  zscript/      HUD, menu items, menu delegate
  fonts/        Rajdhani bitmap fonts (OFL)
  graphics/     title, intermission, skies, selector
  music/        AI-generated soundtrack (non-commercial)
config/         recommended engine settings
tools/          generators: fonts, title/sky art, neon lights, music (MusicGen), benchmark
screenshots/
```

## Licenses

Code: **GPL-3.0**. Third-party assets keep their own licenses — see [CREDITS.md](CREDITS.md).
**The soundtrack is AI-generated with MusicGen (CC-BY-NC 4.0 model): non-commercial use only.**

---

### Español

Mod visual y sonoro para Freedoom con GZDoom: estética cyberpunk neón (cian/magenta), HUD y menús nuevos, cielos nocturnos, luces neón y banda sonora synthwave generada con IA. Necesitas GZDoom y Freedoom (no incluidos). Código bajo GPL-3.0; la música es generada con MusicGen y solo puede usarse sin fines comerciales.
