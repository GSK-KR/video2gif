#!/bin/bash

################################################################################
# Video to GIF Converter with Palette Generation
#
# Description:
#   Converts video files to high-quality GIF format using FFmpeg's two-pass
#   palette generation method. Maintains aspect ratio while scaling to target
#   width and produces optimized GIFs with superior color reproduction.
#
# Usage:
#   ./convert.sh [width] [fps]
#
# Arguments:
#   width - Target width in pixels (optional, default: 640)
#           Height is automatically calculated to maintain aspect ratio
#   fps   - Target frames per second (optional, default: auto-detect, max 30)
#           If not specified, uses original video FPS (capped at 30)
#
# Examples:
#   ./convert.sh           # Use default width (640px), auto FPS
#   ./convert.sh 800       # 800px width, auto FPS
#   ./convert.sh 800 15    # 800px width, 15 FPS
#   ./convert.sh 480 10    # 480px width, 10 FPS (smaller file size)
#
# Input:
#   Video files in ./input/ directory
#   Supported formats: MP4, AVI, MOV, MKV, WebM, FLV, WMV
#
# Output:
#   GIF files in ./output/ directory
#   Named: [original_filename].gif
#
# Requirements:
#   - FFmpeg (with FFprobe)
#   - Bash 4.0+
#
# Author: Claude Code
# Version: 1.1.0
################################################################################

# Note: Not using 'set -e' to allow proper error handling in loops

# Color codes for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Check if FFmpeg is installed
if ! command -v ffmpeg &> /dev/null; then
    echo -e "${RED}Error: FFmpeg is not installed.${NC}"
    echo "Please install FFmpeg:"
    echo "  Ubuntu/Debian: sudo apt install ffmpeg"
    echo "  MacOS: brew install ffmpeg"
    echo "  Windows: Download from https://ffmpeg.org/download.html"
    exit 1
fi

# Check if FFprobe is installed
if ! command -v ffprobe &> /dev/null; then
    echo -e "${RED}Error: FFprobe is not installed.${NC}"
    echo "FFprobe usually comes with FFmpeg installation."
    exit 1
fi

# Parse and validate width parameter
# If no argument provided, use default width of 640px
# Otherwise, validate that the argument is a positive integer
if [ -z "$1" ]; then
    echo -e "${YELLOW}Width not specified. Using default: 640${NC}"
    WIDTH=640
else
    WIDTH=$1
    # Validate width is a number
    if ! [[ "$WIDTH" =~ ^[0-9]+$ ]]; then
        echo -e "${RED}Error: Width must be a positive integer${NC}"
        exit 1
    fi
fi

# Parse and validate FPS parameter
# If no argument provided, FPS will be auto-detected per video (capped at 30)
# Otherwise, validate that the argument is a positive number
FPS_MODE="auto"
TARGET_FPS=""
if [ -n "$2" ]; then
    TARGET_FPS=$2
    # Validate FPS is a number (supports decimals)
    if ! [[ "$TARGET_FPS" =~ ^[0-9]+([.][0-9]+)?$ ]]; then
        echo -e "${RED}Error: FPS must be a positive number${NC}"
        exit 1
    fi
    FPS_MODE="manual"
    echo -e "${YELLOW}FPS specified: ${TARGET_FPS}${NC}"
fi

# Define directories
INPUT_DIR="./input"
OUTPUT_DIR="./output"
TEMP_DIR="./temp"

# Create directories if they don't exist
mkdir -p "$INPUT_DIR" "$OUTPUT_DIR" "$TEMP_DIR"

# Count video files
video_count=$(find "$INPUT_DIR" -type f \( -iname "*.mp4" -o -iname "*.avi" -o -iname "*.mov" -o -iname "*.mkv" -o -iname "*.webm" -o -iname "*.flv" -o -iname "*.wmv" \) | wc -l)

if [ "$video_count" -eq 0 ]; then
    echo -e "${YELLOW}No video files found in $INPUT_DIR${NC}"
    echo "Supported formats: mp4, avi, mov, mkv, webm, flv, wmv"
    exit 0
fi

echo -e "${GREEN}Found $video_count video file(s) in $INPUT_DIR${NC}"
echo -e "${GREEN}Target width: ${WIDTH}px (height will be auto-scaled)${NC}"
echo ""

################################################################################
# Main Conversion Loop
#
# Process each video file in the input directory:
# 1. Extract video dimensions using ffprobe
# 2. Calculate target height maintaining aspect ratio
# 3. Generate optimal color palette (256 colors)
# 4. Convert video to GIF using the generated palette
# 5. Clean up temporary files
################################################################################

processed=0  # Counter for successfully processed videos
failed=0     # Counter for failed conversions

# Process each supported video format
shopt -s nullglob  # Enable null glob (empty array if no matches)
for video_file in "$INPUT_DIR"/*.mp4 "$INPUT_DIR"/*.MP4 \
                  "$INPUT_DIR"/*.avi "$INPUT_DIR"/*.AVI \
                  "$INPUT_DIR"/*.mov "$INPUT_DIR"/*.MOV \
                  "$INPUT_DIR"/*.mkv "$INPUT_DIR"/*.MKV \
                  "$INPUT_DIR"/*.webm "$INPUT_DIR"/*.WEBM \
                  "$INPUT_DIR"/*.flv "$INPUT_DIR"/*.FLV \
                  "$INPUT_DIR"/*.wmv "$INPUT_DIR"/*.WMV; do
    # Skip if file doesn't exist (safety check)
    [ -f "$video_file" ] || continue

    # Extract filename without path and extension for output naming
    filename=$(basename "$video_file")
    filename_no_ext="${filename%.*}"

    # Define output GIF path
    output_gif="$OUTPUT_DIR/${filename_no_ext}.gif"

    echo -e "${YELLOW}Processing: $filename${NC}"

    # ========================================================================
    # Step 0: Extract video dimensions and FPS using ffprobe
    # ========================================================================
    # Query the first video stream for width, height, and frame rate
    # Format: WIDTHxHEIGHT (e.g., 1920x1080)
    video_info=$(ffprobe -v error -select_streams v:0 -show_entries stream=width,height -of csv=s=x:p=0 "$video_file" 2>&1)

    if [ $? -ne 0 ]; then
        echo -e "${RED}  ✗ Failed to get video info for $filename${NC}"
        ((failed++))
        continue
    fi

    # Parse dimensions
    original_width=$(echo "$video_info" | cut -d'x' -f1)
    original_height=$(echo "$video_info" | cut -d'x' -f2)

    # Detect original FPS
    # Extract frame rate from video (format: "30/1" or "29.97")
    original_fps=$(ffprobe -v error -select_streams v:0 -show_entries stream=r_frame_rate -of default=noprint_wrappers=1:nokey=1 "$video_file" 2>&1)

    # Convert fractional FPS to decimal (e.g., "30/1" -> 30, "24000/1001" -> 23.976)
    if [[ "$original_fps" == *"/"* ]]; then
        numerator=$(echo "$original_fps" | cut -d'/' -f1)
        denominator=$(echo "$original_fps" | cut -d'/' -f2)
        original_fps=$(awk "BEGIN {printf \"%.3f\", $numerator/$denominator}")
    fi

    # Determine FPS to use for this video
    if [ "$FPS_MODE" = "manual" ]; then
        # Use user-specified FPS
        use_fps=$TARGET_FPS
    else
        # Auto-detect: use original FPS, capped at 30
        use_fps=$(awk "BEGIN {if ($original_fps > 30) print 30; else print $original_fps}")
    fi

    # Round FPS to 3 decimal places for display
    use_fps_display=$(awk "BEGIN {printf \"%.1f\", $use_fps}")

    # Calculate target height maintaining aspect ratio
    # Formula: new_height = target_width * original_height / original_width
    height=$((WIDTH * original_height / original_width))

    # Ensure height is even (required by some video codecs)
    # Add 1 if height is odd
    if [ $((height % 2)) -ne 0 ]; then
        height=$((height + 1))
    fi

    echo "  Original: ${original_width}x${original_height} @ ${original_fps} fps"
    echo "  Target: ${WIDTH}x${height} @ ${use_fps_display} fps"

    # ========================================================================
    # Step 1/3: Generate Optimal Color Palette
    # ========================================================================
    # Create a temporary palette PNG that contains the optimal 256 colors
    # for this specific video. This dramatically improves GIF quality.
    #
    # Parameters:
    # - fps: Sample at specified frames per second (auto-detected or user-specified)
    # - scale: Resize to target dimensions
    # - flags=lanczos: Use high-quality Lanczos scaling algorithm
    # - palettegen: Analyze video and generate optimal palette
    # - stats_mode=diff: Consider temporal differences for better colors
    palette_file="$TEMP_DIR/${filename_no_ext}_palette.png"

    echo "  Step 1/3: Generating palette..."
    ffmpeg_output=$(ffmpeg -v warning -i "$video_file" -vf "fps=${use_fps},scale=${WIDTH}:${height}:flags=lanczos,palettegen=stats_mode=diff" -y "$palette_file" 2>&1)
    if [ $? -ne 0 ] || echo "$ffmpeg_output" | grep -qi error; then
        echo -e "${RED}  ✗ Failed to generate palette for $filename${NC}"
        echo "$ffmpeg_output"
        ((failed++))
        continue
    fi

    # ========================================================================
    # Step 2/3: Convert Video to GIF Using Generated Palette
    # ========================================================================
    # Use the generated palette to convert video to GIF format
    #
    # Parameters:
    # - fps: Output frames per second (auto-detected or user-specified)
    # - scale: Resize with Lanczos algorithm
    # - paletteuse: Apply the generated palette
    # - dither=bayer: Use Bayer dithering for smooth gradients
    # - bayer_scale=5: Dithering intensity (0-5, higher = more dithering)
    # - diff_mode=rectangle: Optimize for better compression
    echo "  Step 2/3: Converting to GIF with palette..."
    ffmpeg_output=$(ffmpeg -v warning -i "$video_file" -i "$palette_file" -lavfi "fps=${use_fps},scale=${WIDTH}:${height}:flags=lanczos[x];[x][1:v]paletteuse=dither=bayer:bayer_scale=5:diff_mode=rectangle" -y "$output_gif" 2>&1)
    if [ $? -ne 0 ] || echo "$ffmpeg_output" | grep -qi error; then
        echo -e "${RED}  ✗ Failed to convert $filename to GIF${NC}"
        echo "$ffmpeg_output"
        ((failed++))
        rm -f "$palette_file"
        continue
    fi

    # Clean up temporary palette file
    rm -f "$palette_file"

    # ========================================================================
    # Step 3/3: Report Success
    # ========================================================================
    # Get output file size for user feedback
    output_size=$(du -h "$output_gif" | cut -f1)

    echo "  Step 3/3: Complete!"
    echo -e "${GREEN}  ✓ Created: ${filename_no_ext}.gif (${output_size})${NC}"
    echo ""

    ((processed++))
done

# Clean up temp directory
rm -rf "$TEMP_DIR"

# Summary
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo -e "${GREEN}Conversion Complete!${NC}"
echo "  Processed: $processed"
if [ "$failed" -gt 0 ]; then
    echo -e "  ${RED}Failed: $failed${NC}"
fi
echo "  Output directory: $OUTPUT_DIR"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
