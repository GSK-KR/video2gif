# 비디오를 GIF로 변환기 🎬→🖼️

FFmpeg 팔레트 생성 기능을 활용한 고품질 비디오-GIF 변환기. 최적의 색상 재현과 파일 크기를 제공합니다.

## 기능

- ✅ **일괄 변환**: 여러 비디오를 한번에 자동 처리
- 🎨 **고품질**: 2단계 팔레트 생성으로 뛰어난 색상 정확도
- 📐 **스마트 크기 조정**: 가로 길이 지정 시 세로 길이 자동 비율 유지
- 🎬 **유연한 FPS 제어**: 수동 FPS 설정 또는 자동 감지 (최대 30fps)
- 🎯 **다양한 형식**: MP4, AVI, MOV, MKV, WebM, FLV, WMV 지원 (대소문자 구분 없음)
- 📊 **진행 상황 추적**: 색상 코딩된 실시간 변환 진행 상황
- 🧹 **자동 정리**: 임시 파일 자동 관리
- 🔄 **강력한 에러 처리**: 개별 파일 실패 시에도 계속 처리

## 필수 요구사항

### FFmpeg 설치

**Ubuntu/Debian:**
```bash
sudo apt update
sudo apt install ffmpeg
```

**MacOS:**
```bash
brew install ffmpeg
```

**Windows:**
[FFmpeg 공식 웹사이트](https://ffmpeg.org/download.html)에서 다운로드 후 PATH에 추가

**설치 확인:**
```bash
ffmpeg -version
ffprobe -version
```

## 설치 방법

1. 이 저장소를 클론하거나 다운로드:
```bash
git clone <repository-url>
cd video2gif
```

2. 스크립트에 실행 권한 부여:
```bash
chmod +x convert.sh
```

3. 디렉토리 구조 확인:
```
video2gif/
├── convert.sh
├── input/      # 여기에 비디오 파일 넣기
└── output/     # GIF 파일이 생성됨
```

## 사용법

### 기본 사용법

```bash
# 기본 설정 (640px 가로, 자동 FPS)
./convert.sh

# 사용자 지정 가로 길이 (자동 FPS)
./convert.sh 800

# 사용자 지정 가로 길이와 FPS
./convert.sh 800 15

# 작은 파일 크기로 변환
./convert.sh 480 10
```

**매개변수:**
- `width`: 목표 가로 길이 (픽셀 단위, 선택사항, 기본값: 640)
- `fps`: 목표 초당 프레임 (선택사항, 기본값: 자동 감지, 최대 30)

### 단계별 가이드

1. **비디오 추가**: `input/` 폴더에 비디오 파일 넣기
   ```bash
   cp /path/to/your/video.mp4 ./input/
   ```

2. **변환 실행**: 원하는 매개변수로 스크립트 실행
   ```bash
   ./convert.sh 640     # 640px 가로, 자동 FPS
   ./convert.sh 640 20  # 640px 가로, 20 FPS
   ```

3. **결과 확인**: `output/` 폴더에서 GIF 파일 확인
   ```bash
   ls -lh output/
   ```

## 예제

### 예제 1: 표준 품질 (자동 FPS)
```bash
./convert.sh 640
```
- 출력: 원본 FPS로 640px 가로 GIF (최대 30fps)
- 용도: 일반 공유, 소셜 미디어
- 파일 크기: 중간
- 품질: 높음 (원본 부드러움 유지)

### 예제 2: FPS 감소한 고품질
```bash
./convert.sh 1280 20
```
- 출력: 20 FPS로 1280px 가로 GIF
- 용도: 고해상도 디스플레이, 프레젠테이션
- 파일 크기: 크지만 최적화됨
- 품질: 매우 높은 해상도에 부드러운 모션

### 예제 3: 작은 파일 크기
```bash
./convert.sh 320 10
```
- 출력: 10 FPS로 320px 가로 GIF
- 용도: 썸네일, 모바일, 대역폭 제한
- 파일 크기: 작음
- 품질: 미리보기에 적합

### 예제 4: 부드러운 애니메이션
```bash
./convert.sh 640 30
```
- 출력: 30 FPS로 640px 가로 GIF
- 용도: 부드럽고 유연한 애니메이션
- 파일 크기: 프레임이 많아 큼
- 품질: 매우 부드러운 모션

### 예제 5: 일괄 처리
```bash
# 여러 비디오 추가
cp video1.mp4 video2.mov video3.avi input/

# 사용자 지정 설정으로 한번에 변환
./convert.sh 800 15

# output/ 폴더의 결과:
# - video1.gif (800px @ 15fps)
# - video2.gif (800px @ 15fps)
# - video3.gif (800px @ 15fps)
```

## 기술 상세

### 변환 과정

스크립트는 최적 품질을 위해 **2단계 팔레트 생성** 방식 사용:

#### 1단계: 팔레트 생성
```bash
ffmpeg -i input.mp4 -vf "fps=FPS,scale=W:H:flags=lanczos,palettegen=stats_mode=diff" palette.png
```
- 비디오를 분석하여 최적의 256색 팔레트 생성
- `fps`: 원본에서 자동 감지 (최대 30) 또는 사용자 지정
- `stats_mode=diff`: 시간적 차이를 고려하여 더 나은 색상 선택
- Lanczos 스케일링 알고리즘으로 고품질 크기 조정

#### 2단계: GIF 생성
```bash
ffmpeg -i input.mp4 -i palette.png -lavfi "fps=FPS,scale=W:H:flags=lanczos[x];[x][1:v]paletteuse=dither=bayer:bayer_scale=5:diff_mode=rectangle" output.gif
```
- 생성된 팔레트를 사용하여 변환
- Bayer 디더링 (스케일 5)으로 부드러운 색상 그라디언트
- Rectangle diff 모드로 더 나은 압축
- FPS: 원본 비디오에 맞춤 (최대 30fps 제한) 또는 사용자 지정

### 품질 매개변수

| 매개변수 | 값 | 목적 |
|---------|-----|------|
| `fps` | 자동 감지 (최대 30) 또는 사용자 지정 | 파일 크기와 부드러움 제어 |
| `scale` | 사용자 지정 가로 길이 | 수평 해상도 |
| `flags=lanczos` | - | 고품질 스케일링 알고리즘 |
| `palettegen` | stats_mode=diff | 최적 색상 팔레트 생성 |
| `dither` | bayer | 부드러운 색상 전환 |
| `bayer_scale` | 5 | 디더링 강도 |
| `diff_mode` | rectangle | 압축 최적화 |

### FPS 자동 감지

스크립트는 원본 비디오의 프레임 속도를 자동으로 감지하여 변환에 사용:
- **자동 모드** (FPS 미지정): 원본 FPS 사용, 30fps 제한
  - 예: 60fps 비디오 → 30fps GIF
  - 예: 24fps 비디오 → 24fps GIF
- **수동 모드** (FPS 지정): 지정한 FPS 값 사용
  - 예: `./convert.sh 800 15` → 원본과 관계없이 15fps GIF

### 지원 형식

| 형식 | 확장자 | 참고 |
|-----|--------|------|
| MP4 | .mp4 | 가장 일반적, H.264/H.265 |
| AVI | .avi | 구형 형식, 다양한 코덱 |
| MOV | .mov | QuickTime 형식 |
| MKV | .mkv | Matroska 컨테이너 |
| WebM | .webm | 웹 최적화 형식 |
| FLV | .flv | Flash 비디오 |
| WMV | .wmv | Windows Media Video |

## 사용자 지정

### 프레임 속도 조정

**방법 1: 명령줄 매개변수 (권장)**
```bash
./convert.sh 640 15  # FPS를 15로 설정
./convert.sh 640 24  # FPS를 24로 설정
```

**방법 2: 기본 동작 편집**
다른 자동 감지 규칙을 원하면 FPS 감지 로직 수정 (예: 30fps 대신 24fps 제한)

### 디더링 수정

`convert.sh`의 해당 라인 편집:
```bash
# bayer_scale 조정 (0-5)
bayer_scale=3  # 디더링 적음
bayer_scale=5  # 디더링 많음 (기본값)
```

### 기본 가로 길이 변경

`convert.sh` 편집:
```bash
WIDTH=640  # 원하는 기본값으로 변경
```

## 문제 해결

### FFmpeg을 찾을 수 없음
```
Error: FFmpeg is not installed.
```
**해결법**: [필수 요구사항](#필수-요구사항) 지침에 따라 FFmpeg 설치

### 비디오 파일을 찾을 수 없음
```
No video files found in ./input
```
**해결법**:
- 비디오가 `input/` 폴더에 있는지 확인
- 파일 확장자가 지원되는 형식인지 확인
- 파일 이름에 특수 문자가 없는지 확인

### 변환 실패
```
✗ Failed to convert filename.mp4 to GIF
```
**해결법**:
- 비디오 파일이 손상되었는지 확인: `ffprobe input/filename.mp4`
- 디스크 공간 충분한지 확인: `df -h`
- 다른 가로 길이 값으로 시도
- FFmpeg 버전 확인: `ffmpeg -version` (v4.0+ 권장)

### 권한 거부
```
bash: ./convert.sh: Permission denied
```
**해결법**: 스크립트를 실행 가능하게 만들기
```bash
chmod +x convert.sh
```

### 큰 출력 파일
**해결법**:
- 가로 길이 줄이기: `./convert.sh 480`
- 프레임 속도 낮추기: `./convert.sh 640 10`
- GIF 변환 전 비디오 길이 줄이기
- 변환 전 비디오 압축 사용

### 느린 변환
**최적화 팁**:
- 더 작은 가로 길이 값 사용
- 변환 전 원본 비디오 해상도 줄이기
- 임시 파일에 SSD 스토리지 사용
- 리소스 집약적인 다른 애플리케이션 닫기

## 성능

### 변환 속도
다음에 따라 달라짐:
- 비디오 길이 및 해상도
- 목표 GIF 크기
- CPU 성능
- 디스크 I/O 속도

**일반적인 성능** (최신 하드웨어 기준):
- 30초 1080p 비디오 → 640px GIF: ~10-20초
- 10초 720p 비디오 → 480px GIF: ~5-10초

### 파일 크기

**대략적인 출력 크기**:
- 10초 비디오 @ 320px: 0.5-2 MB
- 10초 비디오 @ 640px: 2-5 MB
- 10초 비디오 @ 1280px: 5-15 MB

*참고: 실제 크기는 비디오 복잡도와 움직임에 따라 달라짐*

## 고급 사용법

### 특정 파일 타입만 처리
```bash
# convert.sh의 해당 라인을 수정하여 MP4 파일만 처리
for video_file in "$INPUT_DIR"/*.mp4; do
```

### 출력에 타임스탬프 추가
```bash
# 타임스탬프를 포함하도록 수정
output_gif="$OUTPUT_DIR/${filename_no_ext}_$(date +%Y%m%d_%H%M%S).gif"
```

## 모범 사례

1. **비디오 준비**
   - 변환 전 비디오를 필수 콘텐츠로 자르기
   - 불필요한 오디오 제거 (GIF는 오디오가 없음)
   - 먼저 원본 비디오 압축 고려

2. **품질 vs 크기**
   - 일반 웹 사용: 480-640px
   - 썸네일 및 미리보기: 320px
   - 품질이 중요한 경우에만: 800px+

3. **일괄 처리**
   - 더 나은 시간 예측을 위해 비슷한 길이의 비디오 그룹화
   - 많은 비디오 처리 시 디스크 공간 모니터링
   - 입력 파일에 일관된 명명 규칙 사용

4. **최적화**
   - 품질 설정 확인을 위해 먼저 한 비디오로 테스트
   - 콘텐츠에 따라 프레임 속도 조정 (높은 움직임 = 높은 fps)
   - 정적 콘텐츠는 낮은 fps로 파일 크기 줄이기

## FAQ

**Q: 왜 팔레트 생성을 사용하나요?**
A: GIF는 256색만 지원합니다. 팔레트 생성은 비디오를 분석하여 최적의 256색을 선택하므로 더 나은 품질과 작은 파일 크기를 제공합니다.

**Q: 비디오의 일부만 변환할 수 있나요?**
A: 네, 먼저 FFmpeg으로 세그먼트를 추출하세요:
```bash
ffmpeg -i input.mp4 -ss 00:00:10 -t 00:00:05 -c copy input/segment.mp4
./convert.sh 640
```

**Q: 왜 GIF 파일이 큰가요?**
A: GIF 파일 크기는 크기, 길이, 프레임 속도, 콘텐츠 복잡도에 따라 달라집니다. 이러한 요소를 줄이면 파일 크기가 줄어듭니다.

**Q: 텍스트나 워터마크를 추가할 수 있나요?**
A: 네, 오버레이 필터를 포함하도록 FFmpeg 명령을 수정하세요. [FFmpeg drawtext 문서](https://ffmpeg.org/ffmpeg-filters.html#drawtext) 참조.

**Q: 출력 폴더를 어떻게 변경하나요?**
A: `convert.sh`에서 수정:
```bash
OUTPUT_DIR="/path/to/your/output/folder"
```

## 기여

개선 사항과 제안 환영합니다! 고려 사항:
- 추가 출력 형식 (WebP, APNG)
- 품질 프리셋 (낮음/중간/높음)
- 긴 변환을 위한 진행률 표시줄
- 여러 파일에 대한 병렬 처리
- 구성 파일 지원

## 라이선스

이 스크립트는 개인 및 상업적 사용을 위해 있는 그대로 제공됩니다.

## 크레딧

선도적인 멀티미디어 프레임워크 [FFmpeg](https://ffmpeg.org/)로 제작되었습니다.

## 관련 리소스

- [FFmpeg 문서](https://ffmpeg.org/documentation.html)
- [FFmpeg Wiki - GIF 최적화](https://trac.ffmpeg.org/wiki/Encode/HighQualityGifs)
- [팔레트 생성 설명](https://blog.pkh.me/p/21-high-quality-gif-with-ffmpeg.html)

## 변경 로그

### 버전 1.1.0
- **추가**: 수동 프레임 속도 제어를 위한 FPS 매개변수 지원
- **추가**: 원본 비디오에서 자동 FPS 감지 (30fps 제한)
- **개선**: 변환 진행 상황에 원본 및 목표 FPS 표시
- **향상**: 파일 크기 vs 부드러움 절충 제어 개선

### 버전 1.0.1
- **수정**: 첫 번째 비디오만 변환되던 일괄 처리 버그
- **수정**: 스크립트가 `set -e`와 에러 체크를 올바르게 처리
- **개선**: 실패 시 자세한 출력을 통한 더 나은 에러 처리
- **추가**: 대소문자 구분 없는 파일 확장자 매칭 (예: .MP4, .mp4)
- **추가**: 누락된 파일 타입의 우아한 처리를 위한 `nullglob` 옵션

### 버전 1.0.0
- 팔레트 기반 고품질 GIF 변환 초기 릴리스
- 7가지 주요 비디오 형식 지원
- 자동 종횡비 보존
- 일괄 처리 기능
- 색상 코딩된 진행 상황 출력
