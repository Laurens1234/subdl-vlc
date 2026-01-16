# SubDL VLC Extension

A VLC media player extension that automatically downloads subtitles from [SubDL](https://subdl.com).

## Features

- 🔍 Automatically searches for subtitles based on the currently playing file name
- 📥 Downloads and loads subtitles directly into VLC
- 🎬 Supports SRT subtitle format

## Installation

### 1. Get a SubDL API Key

1. Go to [SubDL.com](https://subdl.com) and create an account
2. Navigate to your account settings and generate an API key
3. Copy your API key

### 2. Install the Extension

#### Windows
Copy the files to:
```
%APPDATA%\vlc\lua\extensions\
```

#### macOS
Copy the files to:
```
~/Library/Application Support/org.videolan.vlc/lua/extensions/
```

#### Linux
Copy the files to:
```
~/.local/share/vlc/lua/extensions/
```

### 3. Set Up Your API Key

1. Create a folder called `subdl` inside your VLC extensions directory
2. Create a file called `api_key.txt` inside the `subdl` folder
3. Paste your SubDL API key into this file (just the key, nothing else)

**Example structure (Windows):**
```
%APPDATA%\vlc\lua\extensions\
├── subdl_vlc.lua
└── subdl\
    └── api_key.txt
```

### 4. Restart VLC

Close and reopen VLC Media Player for the extension to load.

## Usage

1. Open a video file in VLC
2. Go to **View** → **SubDL Subtitles** → **Download Subtitles**
3. The extension will automatically search for and load subtitles

## Troubleshooting

### Extension not showing in VLC
- Make sure the `.lua` file is in the correct extensions folder
- Restart VLC completely

### "API key not found" error
- Verify the `api_key.txt` file exists in the `subdl` subfolder
- Make sure the file contains only your API key (no extra spaces or newlines)

### No subtitles found
- Try renaming your video file to a cleaner format (e.g., `Movie Name (2024).mkv`)
- Check if subtitles are available on [SubDL.com](https://subdl.com) for your video

## File Structure

```
subdl_vlc.lua      # Main extension file
subdl/
└── api_key.txt    # Your SubDL API key (not included - you must create this)
```

## License

MIT License - Feel free to modify and distribute.

## Credits

- [SubDL](https://subdl.com) for providing the subtitle API
- VLC Media Player for the excellent extension system
