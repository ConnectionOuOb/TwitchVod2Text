#!/usr/bin/env bash
# Download a Twitch stream or VOD and optionally write local Whisper subtitles.

set -u
set -o pipefail

usage() {
    cat <<'EOF'
Usage:
  ./twitchvod2text.sh [--once] [--subs] <save_dir> <twitch_url>

Options:
  --once   Capture one item, then exit
  --subs   After download, extract audio and run local Whisper

Only twitch.tv / twitch.com URLs are accepted.
Requires: streamlink, ffmpeg. --subs also requires whisper.
EOF
}

ONCE=0
SUBS=0
ARGS=()

while [[ $# -gt 0 ]]; do
    case "$1" in
        -h|--help)
            usage
            exit 0
            ;;
        --once)
            ONCE=1
            shift
            ;;
        --subs)
            SUBS=1
            shift
            ;;
        --)
            shift
            ARGS+=("$@")
            break
            ;;
        -*)
            echo "Unknown option: $1" >&2
            usage >&2
            exit 2
            ;;
        *)
            ARGS+=("$1")
            shift
            ;;
    esac
done

if [[ ${#ARGS[@]} -ne 2 ]]; then
    usage >&2
    exit 2
fi

SAVE_DIR=${ARGS[0]}
STREAM_URL=${ARGS[1]}
STREAM_URL_LC=$(tr '[:upper:]' '[:lower:]' <<<"$STREAM_URL")

if [[ ! "$STREAM_URL_LC" =~ ^https://([a-z0-9-]+\.)*(twitch\.tv|twitch\.com)(/|$) ]]; then
    echo "URL must be an https Twitch address" >&2
    exit 2
fi

need_cmd() {
    if ! command -v "$1" >/dev/null 2>&1; then
        echo "Missing required command: $1" >&2
        exit 1
    fi
}

need_cmd streamlink
need_cmd ffmpeg
if [[ "$SUBS" -eq 1 ]]; then
    need_cmd whisper
fi

mkdir -p "$SAVE_DIR" || {
    echo "Unable to create save directory: $SAVE_DIR" >&2
    exit 1
}

STOP=0
CHILD_PID=""

cleanup() {
    STOP=1
    if [[ -n "$CHILD_PID" ]] && kill -0 "$CHILD_PID" 2>/dev/null; then
        kill "$CHILD_PID" 2>/dev/null || true
        wait "$CHILD_PID" 2>/dev/null || true
    fi
}

trap cleanup INT TERM

vod_name=$(basename "$STREAM_URL")
vod_name=${vod_name%%\?*}
vod_name=${vod_name%%\#*}
if [[ -z "$vod_name" || "$vod_name" == "/" ]]; then
    vod_name="twitch"
fi
# Keep filenames conservative.
vod_name=$(tr -cd 'A-Za-z0-9._-' <<<"$vod_name")
if [[ -z "$vod_name" ]]; then
    vod_name="twitch"
fi

remux_to_mp4() {
    local src="$1"
    local dst="$2"
    if ffmpeg -nostdin -i "$src" -c copy -y "$dst"; then
        return 0
    fi
    ffmpeg -nostdin -i "$src" -c:v copy -c:a copy -bsf:a aac_adtstoasc -y "$dst"
}

capture_once() {
    local now_date vod_media vod_mp4 vod_wav
    now_date=$(date '+%Y-%m-%d_%H-%M-%S')
    vod_media="${SAVE_DIR}/${vod_name}.${now_date}.media"
    vod_mp4="${SAVE_DIR}/${vod_name}.${now_date}.mp4"
    vod_wav="${SAVE_DIR}/${vod_name}.${now_date}.wav"

    echo "Capture start: $now_date"
    streamlink --retry-open 3 --hls-live-restart --output "$vod_media" "$STREAM_URL" best &
    CHILD_PID=$!
    if ! wait "$CHILD_PID"; then
        CHILD_PID=""
        echo "streamlink failed" >&2
        rm -f "$vod_media"
        return 1
    fi
    CHILD_PID=""

    if [[ ! -s "$vod_media" ]]; then
        echo "No media written" >&2
        return 1
    fi

    if ! remux_to_mp4 "$vod_media" "$vod_mp4"; then
        echo "ffmpeg remux failed" >&2
        return 1
    fi
    rm -f "$vod_media"

    if [[ "$SUBS" -eq 1 ]]; then
        if ! ffmpeg -nostdin -i "$vod_mp4" -vn -ar 16000 -ac 1 -f wav -y "$vod_wav"; then
            echo "ffmpeg audio extract failed" >&2
            return 1
        fi
        if ! whisper --language Chinese --model large "$vod_wav" \
            --initial_prompt "以下是繁體中文的句子。" \
            --output_dir "$SAVE_DIR" \
            --output_format srt; then
            echo "whisper failed" >&2
            return 1
        fi
        rm -f "$vod_wav"
    fi
    echo "Wrote $vod_mp4"
}

while [[ "$STOP" -eq 0 ]]; do
    if ! capture_once; then
        if [[ "$ONCE" -eq 1 ]]; then
            exit 1
        fi
        echo "Capture failed; retrying in 5 seconds" >&2
        sleep 5
        continue
    fi
    if [[ "$ONCE" -eq 1 ]]; then
        break
    fi
    sleep 2
done
