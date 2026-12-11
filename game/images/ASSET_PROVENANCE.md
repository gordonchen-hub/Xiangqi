# Original visual asset notes

The custom game artwork in this directory was replaced on 2026-09-07 to remove
recognizable or source-unknown third-party imagery.

## Generated chapter backgrounds

The following five files were generated with OpenAI's built-in image generation
tool. The JPEG chapter scenes were center-cropped to 1920x1080 for Ren'Py, and
the 16:9 PNG hub scene is scaled to the same canvas in `game/script.rpy`:

- `garden.jpg`: rain-wet East Asian near-future city park transformed by Chinese
  chess culture; jade, rain gray, muted bronze; cinematic semi-realistic digital
  matte painting; no logos, watermark, or recognizable franchise designs.
- `black market.jpg`: original underground black-market xiangqi hall with worn
  tables, anonymous spectators, brass fixtures, and restrained red/teal token
  light; cinematic painterly concept art; no logos or franchise designs.
- `mechanical.jpg`: original Deep-Blue Core laboratory with a suspended faceted
  blue energy core, mechanical xiangqi pieces, catwalks, steel and brass; no
  recognizable robots, laboratories, or franchise designs.
- `God.jpg`: original celestial xiangqi battlefield with a non-human arbiter made
  of cloud, stone, gold light, and geometric eyes facing a lone challenger; no
  recognizable film, game, comic, or superhero character design.
- `room.png`: original circular xiangqi strategy hall with dark timber, brass,
  restrained jade light, an empty central board, and no characters or logos.

Shared prompt direction: cohesive original East Asian science-fantasy visual
novel art, cinematic semi-realism, strong readable silhouettes, painterly
texture, no logos, no watermark, and no recognizable copyrighted characters,
costumes, locations, or franchise-specific designs.

## Programmatically drawn game art

`board_bg.png`, `board_bg-1.png` through `board_bg-4.png`, and every PNG in
`pieces/` were drawn from original geometry and color definitions by
`tools/generate_original_assets.ps1`. The five boards share exact 706x716
dimensions and identical 9x10 intersection coordinates so piece placement stays
consistent across chapters. The script also draws the Chinese labels from
Unicode code points to remain compatible with Windows PowerShell 5.

Ren'Py's stock `game/gui/` template assets were not replaced.

## Audio provenance warning

The existing files `bg_music.mp3`, `eat.mp3`, `lose.mp3`, `move.wav`, and
`win.mp3` predate this artwork replacement. Their licenses and original sources
have not been verified. Audit or replace them before a public/commercial release.
