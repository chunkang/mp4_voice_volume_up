#!/usr/bin/env bash
#
# Author: Chun Kang <kurapa@kurapa.com>
#
set -euo pipefail

APP_DIR="$HOME/.mp4_voice_volume_up"
VENV_DIR="$APP_DIR/venv"

usage() {
    cat <<EOF
Usage: $(basename "$0") <input.mp4>

Increases the audio (voice) volume of an MP4 file.
You will be prompted for a volume multiplier (default: 2).

Example:
  $(basename "$0") meeting.mp4
EOF
}

if [ $# -lt 1 ]; then
    usage
    exit 1
fi

INPUT="$1"

if [ ! -f "$INPUT" ]; then
    echo "Error: file not found: $INPUT" >&2
    exit 1
fi

if ! command -v ffmpeg >/dev/null 2>&1; then
    echo "ffmpeg not found — installing..."
    if command -v brew >/dev/null 2>&1; then
        brew install ffmpeg
    elif command -v apt-get >/dev/null 2>&1; then
        sudo apt-get update && sudo apt-get install -y ffmpeg
    else
        echo "Error: could not auto-install ffmpeg. Please install it manually." >&2
        exit 1
    fi
fi

if ! command -v python3 >/dev/null 2>&1; then
    echo "Error: python3 is required but not found." >&2
    exit 1
fi

if [ ! -d "$VENV_DIR" ]; then
    echo "Creating Python venv at $VENV_DIR ..."
    mkdir -p "$APP_DIR"
    python3 -m venv "$VENV_DIR"
fi

# shellcheck disable=SC1091
source "$VENV_DIR/bin/activate"

if ! python -c "import ffmpeg" >/dev/null 2>&1; then
    echo "Installing Python dependencies..."
    pip install --quiet --upgrade pip
    pip install --quiet ffmpeg-python
fi

read -r -p "Volume multiplier (default 2): " VOLUME
VOLUME="${VOLUME:-2}"

INPUT_PATH="$INPUT" VOLUME="$VOLUME" python3 - <<'PYEOF'
import os
import sys
import ffmpeg

input_path = os.environ["INPUT_PATH"]
volume = os.environ["VOLUME"]

try:
    float(volume)
except ValueError:
    print(f"Error: volume must be a number, got: {volume!r}", file=sys.stderr)
    sys.exit(1)

base, ext = os.path.splitext(input_path)
output_path = f"{base}_vol{volume}{ext}"

stream = ffmpeg.input(input_path)
audio = stream.audio.filter("volume", volume)
video = stream.video
ffmpeg.output(video, audio, output_path, vcodec="copy").overwrite_output().run()

print(f"\nCreated: {output_path}")
PYEOF
