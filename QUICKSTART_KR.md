# 빠른 시작 가이드

## 1. FFmpeg 설치

```bash
# Ubuntu/Debian
sudo apt install ffmpeg

# MacOS
brew install ffmpeg

# 설치 확인
ffmpeg -version
```

## 2. 설정

```bash
# 스크립트 실행 권한 부여
chmod +x convert.sh

# 디렉토리 확인
ls -la
# 확인 사항: input/ 및 output/ 폴더
```

## 3. 비디오 추가

```bash
# 비디오를 input 폴더에 복사
cp /path/to/video.mp4 ./input/
```

## 4. 변환

```bash
# 기본 크기 및 자동 FPS
./convert.sh

# 사용자 지정 크기, 자동 FPS
./convert.sh 800   # 800px 가로

# 사용자 지정 크기 및 FPS
./convert.sh 800 15   # 800px 가로, 15 FPS
./convert.sh 480 10   # 480px 가로, 10 FPS (작은 파일)
```

## 5. 결과 확인

```bash
# output 폴더 확인
ls -lh output/

# GIF가 준비되었습니다!
```

## 일반 설정

| 가로 | FPS | 용도 | 파일 크기 |
|-----|-----|------|----------|
| 320px | 10 | 썸네일/모바일 | 작음 |
| 480px | 15 | 웹/소셜 미디어 | 중간-작음 |
| 640px | auto | 표준 웹 | 중간 |
| 800px | 20 | 고품질 | 중간-큼 |
| 1280px | 24 | Full HD/프레젠테이션 | 큼 |

**FPS 가이드:**
- `auto` (값 없음): 원본 비디오 FPS 사용 (최대 30)
- `10`: 작은 파일, 슬로우 모션에 적합
- `15`: 대부분의 콘텐츠에 좋은 균형
- `20-24`: 고품질 콘텐츠를 위한 부드러운 모션
- `30`: 매우 부드러움, 파일이 큼

## 팁

✅ **해야 할 것:**
- 먼저 한 비디오로 테스트
- 변환 전 긴 비디오 자르기
- 대부분의 웹 사용에는 480-640px 사용
- 원본 비디오를 정리된 상태로 유지

❌ **하지 말아야 할 것:**
- 매우 긴 비디오 변환 (>30초)
- 불필요하게 높은 가로 길이 사용
- 디스크 공간 확인 잊기
- 파일 이름에 특수 문자 사용

## 문제 해결

**FFmpeg을 찾을 수 없나요?**
```bash
# 설치 여부 확인
which ffmpeg
# 없으면 설치 (1단계 참조)
```

**비디오를 찾을 수 없나요?**
```bash
# input 폴더 확인
ls -la input/
# 비디오가 지원되는 확장자인지 확인
```

**권한 거부?**
```bash
chmod +x convert.sh
```

**도움이 필요하신가요?**
자세한 문서는 [README_KR.md](README_KR.md)를 참조하세요.
