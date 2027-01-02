#!/usr/bin/env bash
set -euo pipefail

TARGET="${1:-gemini}"
DIFF="$(git diff HEAD -- index.html sw.js 2>/dev/null || true)"
if [ -z "$DIFF" ]; then
  DIFF="$(git diff --cached -- index.html sw.js 2>/dev/null || true)"
fi
if [ -z "$DIFF" ]; then
  echo "리뷰할 index.html / sw.js 변경사항이 없습니다."
  exit 0
fi

PROMPT="AGENTS.md 규칙(버전 동시 증가, 휴무일, 프라이버시, JS 버그)에 따라 아래 git diff를 한국어로 짧게 리뷰하고 수정할 점만 번호로 알려줘."

if [ "$TARGET" = "gemini" ]; then
  command -v gemini >/dev/null 2>&1 || { echo "gemini CLI가 설치되어 있지 않습니다."; exit 1; }
  printf "%s\n\n%s\n" "$PROMPT" "$DIFF" | gemini -p "위 diff를 AGENTS.md 기준으로 리뷰해줘."
elif [ "$TARGET" = "claude" ]; then
  command -v claude >/dev/null 2>&1 || { echo "claude CLI가 설치되어 있지 않습니다."; exit 1; }
  printf "%s\n\n%s\n" "$PROMPT" "$DIFF" | claude -p "위 diff를 AGENTS.md 기준으로 리뷰해줘."
else
  echo "사용법: ./scripts/review-ai.sh [gemini|claude]"
  exit 1
fi
