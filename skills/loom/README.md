# loom

A pi skill that makes short narrated screen videos of web app features. See SKILL.md.
Adapted from https://github.com/GetOccasion/demo-video-skill (MIT, LICENSE). Changes: quick mode
(1280x800, x264 veryfast, soft subtitles unless --burn), Kokoro on all cores and offline, scripts/check.sh
(frame grid, loudness, Whisper transcript), paths and rules for this server.

One-time setup: `npm i -g --prefix ~/.local agent-browser && agent-browser install`, then
`bash scripts/python scripts/fetch_model.py` (builds the Python environment in ~/.cache/loom and fetches Kokoro).
ffmpeg and ffprobe go in ~/.local/bin.
