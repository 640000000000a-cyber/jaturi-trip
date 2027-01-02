# AGENTS.md — 3-AI 공용 개발 규칙 (Gemini · Claude · Grok)

이 파일은 **제미나이(Gemini), 클로드(Claude), 그록(Grok)** 어느 AI가 작업을 이어받더라도 동일한 품질과 규칙으로 `jaturi-trip` 앱을 개발하기 위한 단일 기준서입니다.

> 작업 시작 전 반드시 [`HANDOFF.md`](./HANDOFF.md)를 먼저 읽어 최신 버전과 직전 작업 내역을 확인하세요.

---

## 1. 프로젝트 기본 정보
- **라이브 앱:** https://640000000000a-cyber.github.io/jaturi-trip/
- **GitHub 저장소:** https://github.com/640000000000a-cyber/jaturi-trip
- **구조:** 단일 파일 PWA (`index.html` + `sw.js` + `jsqr.js` + `manifest.webmanifest`)
- **대상:** 4인 가족(아빠 `p`, 엄마 `m`, 아들 `b`, 딸 `c`) 7박 8일 도쿄 여행 (`2027-01-09` ~ `2027-01-16`)
- **동기화:** Supabase (`trip`, `family`, `trip_log` + Realtime WebSocket)

---

## 2. 3개 AI 역할 분담 (사용자 지정)
| AI | 주력 역할 | 작업 예시 |
|---|---|---|
| **제미나이 (Gemini)** | **디자인 · 검수** | 화면 구성·색상·글꼴·CSS·애니메이션, 커밋 전 변경 내용 검수, 구글 지도 링크 확인 |
| **클로드 (Claude)** | **내용** | 일정·장소·안내 문구, 데이터·마이그레이션(`dayXX()`), 기능 로직, 버그 수정, 커밋·푸시 |
| **그록 (Grok)** | 최신 현지 정보 · 트렌드 · 빠른 아이디어/장소 리서치 | 도쿄/가마쿠라 최신 영업시간·휴무·팝업 확인, 6일차 자유 일정 아이디어 |

**작업 순서:** 디자인(제미나이) → 내용(클로드) → 검수(제미나이). 필요 없는 단계는 건너뛰되 검수는 생략하지 않습니다.
- 클로드는 디자인 변경이 필요하면 임의로 정하지 않고 `agy -p "<디자인 요청>"`으로 제미나이의 안을 받아 적용합니다.
- 두 AI가 `index.html`을 동시에 수정하지 않습니다.

---

## 3. 절대 지켜야 할 개발 규칙 (Must-Follow)
1. **버전 동시 증가:** `index.html`을 수정할 때마다 반드시 두 곳을 함께 올립니다.
   - `index.html`의 `FOOT()` 안 `화면 버전 2027.1.2-XX`
   - `sw.js`의 `const C='jaturi-trip-XX'`
2. **구문 검증 후 커밋:** 푸시 전 반드시 아래 명령으로 JS 문법 오류 0건을 확인합니다.
   ```bash
   node --check sw.js && python3 -c "import re, subprocess, tempfile; h=open('index.html',encoding='utf-8').read(); scripts=re.findall(r'<script[^>]*>(.*?)</script>', h, re.S); [subprocess.run(['node','--check',f.name], check=True) for s in scripts if s.strip() for f in [tempfile.NamedTemporaryFile('w', suffix='.js', delete=False)] if (f.write(s), f.close())]"
   ```
3. **일정 수정은 1회성 마이그레이션으로:**
   - 이미 Supabase에 저장된 가족 여행 데이터를 안전하게 갱신하려면 새 함수 `dayXX()`를 작성하고 `t.days[d].mXX = 1` 플래그로 1회만 실행되게 합니다.
   - `go()`(동기화 함수)와 오프라인 `if(!ON)setTimeout(...)` 양쪽에 등록합니다.
4. **기존 키·스키마 보존:** `jaturi-trip-*` 로컬 스토리지 키, Supabase `kind` 이름(`trip`, `plan`, `book`, `pack`, `ok`, `pay`, `gift`, `line`), 공용 로그인 섹션(`TODO`)은 변경하지 않습니다.
5. **공개 저장소 프라이버시:** 실제 QR 원본, 승차권 개인 URL, 여권번호, 이메일/비밀번호, 가족 실시간 위치는 절대 커밋하지 않습니다.
6. **매장 휴무일·제외 장소 규칙:**
   - 로스트 앤 파운드 도쿄: **화요일 휴무** (19:00 마감)
   - 마루미츠 포터리: **수요일 휴무** (18:00 마감)
   - 더 하베스트 키친 제너럴 스토어(에비스): **토요일 휴무** (19:00 마감)
   - 더 하베스트 스토어 & 카페(가마쿠라): **월·화 휴무** (18:00 마감)
   - **메이지 신궁, 컵누들 박물관**은 사용자 요청으로 제외됨 (재추가 금지).

---

## 4. AI 간 인수인계 프로토콜 (충돌 방지)
1. **작업 전:** `git pull origin main` → `HANDOFF.md` 확인
2. **작업 중:** 같은 파일(`index.html`)을 두 AI가 동시에 수정하지 않고 **순차 작업** (또는 `feat/<ai-name>` 브랜치 후 PR 병합)
3. **작업 후:** 구문 검증 → `HANDOFF.md`의 최신 버전·최근 작업 3줄 갱신 → `git commit & push`

---

## 5. 정액제 0원 제미나이 검수 규칙 (`agy -p`)
로컬 환경에 `claude` CLI와 `agy`(Google Antigravity CLI)가 정액제 계정으로 로그인되어 있다면, `index.html`·`sw.js`를 수정한 뒤 커밋 전에 아래처럼 **제미나이에게 검수**를 요청합니다.

- **누가 작업했든 검수는 제미나이가 맡습니다:**
  ```bash
  ./scripts/review-ai.sh agy
  ```
- 제미나이가 지적한 버그·규칙 위반(버전 누락, 휴무일 충돌, 프라이버시 등)을 수정한 뒤 구문 검증을 통과하고 커밋·푸시합니다.
- `agy`가 설치되어 있지 않거나 오프라인이면 이 단계를 건너뛰고 사용자에게 안내합니다.

