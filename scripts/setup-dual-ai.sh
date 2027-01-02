#!/usr/bin/env bash
set -euo pipefail

echo "=== 1. Node.js 확인 ==="
if ! command -v node >/dev/null 2>&1; then
  echo "Node.js가 필요합니다. https://nodejs.org 에서 LTS 버전을 설치한 뒤 다시 실행해 주세요."
  exit 1
fi
echo "Node $(node -v) 확인됨"

echo ""
echo "=== 2. Claude Code CLI & Gemini CLI 설치 (정액제 0원) ==="
npm install -g @anthropic-ai/claude-code @google/gemini-cli

echo ""
echo "=== 3. 클로드 정액제 로그인 창 열기 ==="
echo "브라우저가 열리면 Claude Pro/Max 정액제 계정으로 로그인해 주세요."
claude login || true

echo ""
echo "=== 4. 제미나이 정액제 로그인 안내 ==="
echo "이제 터미널에 'gemini' 를 한 번 실행하면 Google 계정 로그인 창이 열립니다."
echo "로그인 후 Ctrl+C로 나오면 세팅 완료입니다!"
echo ""
echo "사용 예시 (저장소 폴더에서):"
echo "  claude"
echo "  -> \"6일차 일정 수정하고 ./scripts/review-ai.sh gemini 로 제미나이 리뷰 받아서 반영해줘\""
