$ErrorActionPreference = "Stop"

Write-Host "=== 1. Node.js 확인 ===" -ForegroundColor Cyan
if (-not (Get-Command node -ErrorAction SilentlyContinue)) {
  Write-Host "Node.js가 필요합니다. https://nodejs.org 에서 LTS 버전을 설치한 뒤 다시 실행해 주세요." -ForegroundColor Red
  exit 1
}
Write-Host ("Node " + (node -v) + " 확인됨")

Write-Host "`n=== 2. Claude Code CLI & Gemini CLI 설치 (정액제 0원) ===" -ForegroundColor Cyan
npm install -g @anthropic-ai/claude-code @google/gemini-cli

Write-Host "`n=== 3. 클로드 정액제 로그인 창 열기 ===" -ForegroundColor Cyan
Write-Host "브라우저가 열리면 Claude Pro/Max 정액제 계정으로 로그인해 주세요."
claude login

Write-Host "`n=== 4. 제미나이 정액제 로그인 안내 ===" -ForegroundColor Cyan
Write-Host "이제 PowerShell에 'gemini' 를 한 번 실행하면 Google 계정 로그인 창이 열립니다."
Write-Host "로그인 후 Ctrl+C로 나오면 세팅 완료입니다!" -ForegroundColor Green
