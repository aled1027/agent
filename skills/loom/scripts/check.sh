#!/usr/bin/env bash
# Checks a finished loom without ears: a frame grid to look at, loudness, and a Whisper transcript to compare
# with scenes.json.
#
#   bash check.sh <workdir> <name>
#
# Writes <workdir>/build/grid.png and <workdir>/build/heard.txt, prints length, loudness and the transcript.
set -euo pipefail
dir="$1" name="$2" video="$1/build/$2.mp4"
model="$HOME/.local/share/pi-terms/ggml-base.en-q5_1.bin"
len=$(ffprobe -v error -show_entries format=duration -of csv=p=0 "$video")
# One frame per 3 s, up to 40 tiles; enough to see that each scene shows what its narration says.
ffmpeg -v error -y -i "$video" -vf "fps=1/3,scale=320:-1,tile=5x8" -frames:v 1 "$dir/build/grid.png"
echo "length: ${len}s"
ffmpeg -i "$video" -map 0:a -af volumedetect -f null - 2>&1 | grep -E "mean_volume|max_volume" | sed 's/.*\] //'
if command -v whisper-cli >/dev/null && [[ -f "$model" ]]; then
  ffmpeg -v error -y -i "$video" -map 0:a -ar 16000 -ac 1 "$dir/build/heard.wav"
  whisper-cli -m "$model" -np -nt -t "$(nproc)" -f "$dir/build/heard.wav" > "$dir/build/heard.txt" 2>/dev/null
  echo "heard:"; cat "$dir/build/heard.txt"
else
  echo "warning: whisper-cli or its model is missing; transcript skipped"
fi
echo "grid: $dir/build/grid.png"
