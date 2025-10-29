# Quick Start Guide

## 1. Install FFmpeg

```bash
# Ubuntu/Debian
sudo apt install ffmpeg

# MacOS
brew install ffmpeg

# Verify installation
ffmpeg -version
```

## 2. Setup

```bash
# Make script executable
chmod +x convert.sh

# Verify directories exist
ls -la
# Should see: input/ and output/ folders
```

## 3. Add Videos

```bash
# Copy your videos to input folder
cp /path/to/video.mp4 ./input/
```

## 4. Convert

```bash
# Default size and auto FPS
./convert.sh

# Custom size, auto FPS
./convert.sh 800   # 800px width

# Custom size and FPS
./convert.sh 800 15   # 800px width, 15 FPS
./convert.sh 480 10   # 480px width, 10 FPS (smaller file)
```

## 5. Get Results

```bash
# Check output folder
ls -lh output/

# Your GIFs are ready!
```

## Common Settings

| Width | FPS | Use Case | File Size |
|-------|-----|----------|-----------|
| 320px | 10 | Thumbnail/Mobile | Small |
| 480px | 15 | Web/Social Media | Medium-Small |
| 640px | auto | Standard Web | Medium |
| 800px | 20 | High Quality | Medium-Large |
| 1280px | 24 | Full HD/Presentations | Large |

**FPS Guide:**
- `auto` (no value): Uses original video FPS (max 30)
- `10`: Small file, acceptable for slow motion
- `15`: Good balance for most content
- `20-24`: Smooth motion for high-quality content
- `30`: Very smooth, larger files

## Tips

✅ **DO:**
- Test with one video first
- Trim long videos before converting
- Use 480-640px for most web use
- Keep source videos organized

❌ **DON'T:**
- Convert very long videos (>30 seconds)
- Use unnecessarily high widths
- Forget to check disk space
- Use special characters in filenames

## Troubleshooting

**FFmpeg not found?**
```bash
# Check if installed
which ffmpeg
# Install if missing (see step 1)
```

**No videos found?**
```bash
# Check input folder
ls -la input/
# Ensure videos have supported extensions
```

**Permission denied?**
```bash
chmod +x convert.sh
```

**Need help?**
See [README.md](README.md) for detailed documentation.
