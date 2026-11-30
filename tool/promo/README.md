# Promo video

`featherwell-promo-1920x1080.mp4` (Play listing video and YouTube) and `youtube-thumbnail-1280x720.png`.

1. Record on the Tab A9 with the release build signed in as the seeded John Doe account (light theme). `lib.sh` has `rec_start`/`rec_stop` (screenrecord, stopped with `pkill -INT` so the mp4 stays playable) and `play`, which taps a solver line from `dart run tool/solve_level.dart <level>`. Clips go to `raw/` (gitignored): `home113` (Home, level 113 solved), `grove35` (Blossom map, level 35 solved), `screens` (Daily, Birdbook, owl page, Wardrobe).
2. Cut list: `scenes.json` (`src`, `a`/`b` trim in seconds, caption `title`/`sub`; captions must describe what the clip shows).
3. Render: `python tool/promo/render.py`. Pillow draws the felt card, captions and intro/outro; one ffmpeg graph (imageio_ffmpeg's binary) trims at 30 fps, masks the screen, fades captions and concats. H.264 crf 19, AAC 192k.
4. Music: Autumn Woods' bed with the six instrument stems joining one by one, from `assets/audio/autumn` (the game's own score, rendered from GeneralUser GS; free for commercial use, see `tool/music/SOUNDFONTS.md`).
5. Publish: upload to YouTube (not a Short), then paste the `youtube.com/watch?v=` URL into Play Console > Main store listing > Video.
