# TwitchVod2Text

Download a Twitch live stream or VOD to a local folder, optionally transcribe it with local Whisper.

- [English](README.md)
- [繁體中文](README.zh-TW.md)

Respect Twitch terms and only download content you are allowed to keep.

## Requirements

- `streamlink`
- `ffmpeg`
- `whisper` only when using `--subs`

Pin example versions in a virtualenv:

```bash
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
```

`ffmpeg` must be installed separately.

## Usage

```bash
./twitchvod2text.sh --once ./data "https://www.twitch.tv/videos/123456789"
./twitchvod2text.sh --once --subs ./data "https://www.twitch.tv/videos/123456789"
./twitchvod2text.sh ./data "https://www.twitch.tv/somechannel"
```

`--once` captures one item and exits. Without `--once`, the script waits and captures again, which is useful for live channels.

Legacy wrappers remain:

- `StramLink2TwitchVod.sh` → download only
- `TwitchVodSub.sh` → download and subtitles

## Security

- Only `https://` Twitch URLs are accepted
- Arguments are quoted
- Filenames are reduced to a conservative character set
- Capture remuxes MPEG-TS or fragmented MP4 into a local MP4
- Whisper failures stop the current capture instead of being ignored
- No Twitch password, OAuth token, or paid API key is stored
- Whisper runs locally

## Checks

```bash
bash -n twitchvod2text.sh StramLink2TwitchVod.sh TwitchVodSub.sh
shellcheck twitchvod2text.sh StramLink2TwitchVod.sh TwitchVodSub.sh
./twitchvod2text.sh --help
```

## License

No license file is included. All rights reserved unless a license is added later.
