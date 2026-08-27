#!/usr/bin/env bash
#
# deploy.sh — GitHub Pages 배포 스크립트
#
# 사용법:
#   ./deploy.sh [저장소 URL] ["커밋 메시지"]
#
#   예시)
#     ./deploy.sh                                     # URL을 물어봄, 커밋 메시지는 타임스탬프로 자동 생성
#     ./deploy.sh git@github.com:me/apple-neo.git      # URL만 지정
#     ./deploy.sh git@github.com:me/apple-neo.git "완성 이펙트 추가"
#
#   전제 조건:
#     - GitHub에 Public 저장소를 이미 만들어둔 상태여야 합니다 (이 스크립트는 저장소를 만들지 않습니다).
#     - 로컬에 git이 설치돼 있어야 합니다.
#
#   하는 일:
#     1. tools/check_deploy.py 로 배포 전 점검 (문제 있으면 중단)
#     2. git 저장소가 없으면 init + remote 설정
#     3. .gitignore 없으면 기본값으로 생성
#     4. add → commit → push
#     5. 예상 배포 URL과 배포 후 확인 체크리스트 출력
#
set -uo pipefail

cd "$(dirname "$0")"

REPO_URL="${1:-}"
COMMIT_MSG="${2:-}"

# ===================== 0. git 설치 확인 =====================
if ! command -v git >/dev/null 2>&1; then
  echo "❌ git이 설치돼 있지 않습니다."
  echo "   macOS: 터미널에서 'xcode-select --install' 실행 (또는 https://git-scm.com/downloads 참고)"
  exit 1
fi

echo "==================================================="
echo " 1) 배포 전 자동 점검"
echo "==================================================="
if ! python3 tools/check_deploy.py; then
  echo ""
  echo "❌ 배포 전 점검에서 문제가 발견돼 배포를 중단합니다."
  echo "   자동으로 고칠 수 있는 항목은 'python3 tools/check_deploy.py --fix' 로 먼저 고쳐보세요."
  exit 1
fi
echo ""

# ===================== 1. 저장소 URL 확인 =====================
EXISTING_REMOTE=""
if [ -d .git ]; then
  EXISTING_REMOTE="$(git remote get-url origin 2>/dev/null || true)"
fi

if [ -z "$REPO_URL" ]; then
  if [ -n "$EXISTING_REMOTE" ]; then
    REPO_URL="$EXISTING_REMOTE"
    echo "ℹ️  이미 설정된 origin을 사용합니다: $REPO_URL"
  else
    read -rp "GitHub 저장소 URL을 입력하세요 (예: git@github.com:me/apple-neo.git): " REPO_URL
  fi
fi

if [ -z "$REPO_URL" ]; then
  echo "❌ 저장소 URL이 없어 배포를 중단합니다."
  exit 1
fi

# ===================== 2. git 저장소 초기화/원격 설정 =====================
echo "==================================================="
echo " 2) git 저장소 준비"
echo "==================================================="
if [ ! -d .git ]; then
  echo "git 저장소가 없어 새로 초기화합니다."
  git init
  git branch -M main
fi

if [ -z "$EXISTING_REMOTE" ]; then
  git remote add origin "$REPO_URL" 2>/dev/null || git remote set-url origin "$REPO_URL"
  echo "origin 설정: $REPO_URL"
elif [ "$EXISTING_REMOTE" != "$REPO_URL" ] && [ -n "$1" ]; then
  echo "⚠️  기존 origin($EXISTING_REMOTE)과 인자로 받은 URL($REPO_URL)이 다릅니다. 기존 origin을 그대로 사용합니다."
  REPO_URL="$EXISTING_REMOTE"
fi
echo ""

# ===================== 3. .gitignore =====================
if [ ! -f .gitignore ]; then
  echo "==================================================="
  echo " 3) .gitignore 생성"
  echo "==================================================="
  cat > .gitignore <<'EOF'
# macOS
.DS_Store

# 원본/작업용 소스 에셋
assets/original/

# 개발용 도구/스크립트
tools/

# 원본 촬영본 등 대용량 미디어
*.mov

# 에디터
.vscode/
.idea/
EOF
  echo ".gitignore 생성 완료"
  echo ""
fi

# ===================== 3b. README.md =====================
if [ ! -f README.md ]; then
  echo "==================================================="
  echo " 3b) README.md 생성"
  echo "==================================================="
  cat > README.md <<'EOF'
# APPLE NEO

웹캠으로 양손을 인식해서, 손가락 10개를 모두 펴면 "MacBook Neo" 완성 이펙트가 뜨는 인터랙티브 웹 프로토타입입니다.

빌드 도구나 서버 없이 `index.html` 파일 하나로 동작하며, GitHub Pages 등 정적 호스팅에 그대로 올릴 수 있습니다.

> ⚠️ **비공식 개인 팬 프로젝트입니다. Apple과 무관하며, 어떠한 공식적인 제휴·후원 관계도 없습니다.**

## 사용법

1. 페이지에 접속해 **카메라 시작** 버튼을 누르고 카메라 권한을 허용하세요.
2. 손 인식 모델(수 MB)이 로딩되는 동안 잠시 기다립니다.
3. 웹캠에 양손을 비추면 손가락에 글자가 표시됩니다. 10개를 모두 펴면 완성 연출이 재생됩니다.

> 🔒 **개인정보**: 손 영상은 브라우저 안에서만 처리됩니다. 어디에도 전송·저장되지 않습니다.

## 로컬 실행 방법

카메라 권한 때문에 `file://`로 더블클릭해서 열면 동작하지 않고, `https` 또는 `localhost`에서 열어야 합니다.

```bash
python3 -m http.server 8080
# 브라우저에서 http://localhost:8080 접속
```

## 사용 기술

- 순수 HTML / CSS / JavaScript (빌드 도구 없음)
- [MediaPipe Tasks Vision — HandLandmarker](https://ai.google.dev/edge/mediapipe/solutions/vision/hand_landmarker): 웹캠 영상에서 양손 랜드마크를 실시간 추론
EOF
  echo "README.md 생성 완료"
  echo ""
fi

# ===================== 4. add → commit → push =====================
echo "==================================================="
echo " 4) 커밋 & 푸시"
echo "==================================================="
git add -A

if git diff --cached --quiet; then
  echo "ℹ️  변경 사항이 없어 커밋을 건너뜁니다."
else
  if [ -z "$COMMIT_MSG" ]; then
    COMMIT_MSG="배포: $(date '+%Y-%m-%d %H:%M:%S')"
  fi
  git commit -m "$COMMIT_MSG"
fi

CURRENT_BRANCH="$(git rev-parse --abbrev-ref HEAD)"

PUSH_OUTPUT="$(mktemp)"
if git push -u origin "$CURRENT_BRANCH" 2>"$PUSH_OUTPUT"; then
  cat "$PUSH_OUTPUT"
  rm -f "$PUSH_OUTPUT"
else
  echo ""
  echo "❌ push에 실패했습니다."
  cat "$PUSH_OUTPUT"
  echo ""
  if grep -qiE "authentication|permission denied|could not read username" "$PUSH_OUTPUT"; then
    echo "→ 인증 실패로 보입니다."
    echo "  - HTTPS URL이면: 'gh auth login' 실행 또는 GitHub Personal Access Token으로 로그인하세요."
    echo "  - SSH URL이면: 'ssh -T git@github.com' 으로 키 등록 상태를 확인하세요."
  elif grep -qiE "repository not found" "$PUSH_OUTPUT"; then
    echo "→ 저장소를 찾을 수 없습니다."
    echo "  - URL 오타 확인: $REPO_URL"
    echo "  - GitHub에서 저장소가 실제로 생성돼 있는지, Public/권한 설정이 맞는지 확인하세요."
  elif grep -qiE "rejected|non-fast-forward|fetch first" "$PUSH_OUTPUT"; then
    echo "→ 원격 브랜치와 로컬 브랜치 이력이 어긋났습니다 (브랜치 불일치)."
    echo "  - 'git pull --rebase origin $CURRENT_BRANCH' 로 먼저 원격 변경 사항을 받아온 뒤 다시 실행하세요."
  else
    echo "→ 원인을 알 수 없는 오류입니다. 위 출력 내용을 확인해주세요."
  fi
  rm -f "$PUSH_OUTPUT"
  exit 1
fi
echo ""

# ===================== 5. 배포 URL + 체크리스트 =====================
echo "==================================================="
echo " 5) 배포 완료"
echo "==================================================="

# git@github.com:owner/repo.git 또는 https://github.com/owner/repo.git 형태에서 owner/repo 추출
OWNER_REPO="$(echo "$REPO_URL" \
  | sed -E 's#^git@github\.com:##; s#^https?://github\.com/##; s#\.git$##')"

if [ -n "$OWNER_REPO" ]; then
  OWNER="${OWNER_REPO%%/*}"
  REPO="${OWNER_REPO##*/}"
  echo "🌐 예상 배포 URL: https://${OWNER}.github.io/${REPO}/"
else
  echo "🌐 GitHub 저장소 Settings → Pages 에서 배포 URL을 확인하세요."
fi
echo "   (GitHub Pages는 반영까지 보통 1~2분 정도 걸립니다.)"
echo ""

echo "✅ 배포 후 직접 확인해야 할 체크리스트:"
echo "  [ ] 시크릿(프라이빗) 창으로 접속 — 카메라 권한이 없는 첫 방문자 상태 확인"
echo "  [ ] 개발자 도구 콘솔에서 404 없는지 — 캐릭터/독/로고 이미지가 전부 로딩되는지 확인"
echo "  [ ] 카메라 권한 팝업이 뜨고, 허용 후 손 인식이 실제로 동작하는지 확인"
echo "  [ ] 폰트가 깨지지 않고 정상 표시되는지 확인 (macOS: SF Pro / 그 외: Inter)"
