# Credits & third-party licenses

| Component | Author | License | Notes |
|---|---|---|---|
| CyberDoom code (ZScript, GLSL shaders, MENUDEF/MAPINFO, Python tools, scripts) | CyberDoom authors | GPL-3.0 (see `LICENSE`) | |
| Neon dynamic lights (`mod/gldefs.neonlights.txt`) | Derived from GZDoom's `lights.pk3` | GPL-3.0 | Colours/sizes remapped by `tools/neonlights.py` |
| Title, intermission and sky images (`mod/graphics/titlehd.png`, `interhd.png`, `sky*hd.png`) | Derived from Freedoom artwork | BSD-3-Clause (`licenses/Freedoom-BSD.txt`) | Recoloured / extended by `tools/titlepic.py` and `tools/skies.py` |
| Rajdhani typeface (bitmap glyphs in `mod/fonts/`, selector graphic) | Indian Type Foundry | SIL OFL 1.1 (`licenses/Rajdhani-OFL.txt`) | Rendered to bitmap fonts by `tools/makefont.py` |
| Music (`mod/music/*.ogg`) | Generated with Meta **MusicGen** (`facebook/musicgen-medium`) | Model weights: CC-BY-NC 4.0 | **AI-generated. Non-commercial use only.** Prompts in `tools/musica/tracks.json` |

**Not included** (download separately): [GZDoom](https://zdoom.org/downloads) (GPL-3.0) and [Freedoom](https://freedoom.github.io/) (BSD-3-Clause).

This project is not affiliated with or endorsed by the Freedoom project, the GZDoom team, id Software or ZeniMax/Microsoft. "Doom" is a trademark of its respective owner.
