# TwitchVod2Text

將 Twitch 直播或 VOD 下載到本機資料夾，並可選擇用本機 Whisper 產生字幕。

- [English](README.md)
- [繁體中文](README.zh-TW.md)

請遵守 Twitch 條款，只下載你有權保存的內容。

## 需求

- `streamlink`
- `ffmpeg`
- 使用 `--subs` 時需要 `whisper`

可用虛擬環境固定範例版本：

```bash
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
```

`ffmpeg` 需另行安裝。

## 使用方式

```bash
./twitchvod2text.sh --once ./data "https://www.twitch.tv/videos/123456789"
./twitchvod2text.sh --once --subs ./data "https://www.twitch.tv/videos/123456789"
./twitchvod2text.sh ./data "https://www.twitch.tv/somechannel"
```

`--once` 只擷取一次後結束。未加 `--once` 時，腳本會等待並再次擷取，適合直播頻道。

舊檔名仍可用：

- `StramLink2TwitchVod.sh`：只下載
- `TwitchVodSub.sh`：下載並產生字幕

## 安全

- 只接受 `https://` 的 Twitch 網址
- 參數皆有正確引號
- 檔名會限制在保守字元集合
- 下載後會把 MPEG-TS 或 fragmented MP4 重新封裝成本機 MP4
- Whisper 失敗會中止該次擷取，不會被忽略
- 不儲存 Twitch 密碼、OAuth 權杖或付費 API 金鑰
- Whisper 在本機執行

## 檢查

```bash
bash -n twitchvod2text.sh StramLink2TwitchVod.sh TwitchVodSub.sh
shellcheck twitchvod2text.sh StramLink2TwitchVod.sh TwitchVodSub.sh
./twitchvod2text.sh --help
```

## 授權

本儲存庫未附授權檔。在另行加入授權之前，保留所有權利。
