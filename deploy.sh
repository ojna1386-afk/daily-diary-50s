#!/usr/bin/env bash
# 50대 마음 일기장 페이지를 수정해 다시 배포할 때 쓰는 스크립트.
# 사용법: ./deploy.sh [원본HTML경로]  (기본값: ../../downloads/daily_diary_50s.html)
# 전제: ojna1386-afk 계정에 공개 저장소 daily-diary-50s 가 이미 있어야 한다.
set -eu
OWNER=ojna1386-afk
REPO=daily-diary-50s
SRC="${1:-../../downloads/daily_diary_50s.html}"
URL="https://$OWNER.github.io/$REPO/"

cd "$(dirname "$0")"
cp "$SRC" index.html

git add -A
if git diff --cached --quiet; then
  echo "변경 없음 — 배포할 내용이 없습니다."
else
  git commit -m "일기장 페이지 갱신 ($(date '+%Y-%m-%d %H:%M'))"
fi

git push origin main
git push origin main:gh-pages

echo "== Pages 재빌드 대기 =="
for i in $(seq 1 12); do
  S=$(gh api "repos/$OWNER/$REPO/pages" --jq '.status' 2>/dev/null || echo "?")
  echo "  try $i: pages status=$S"
  [ "$S" = "built" ] && break
  sleep 10
done

echo "== 접속 확인: $URL =="
for i in $(seq 1 10); do
  CODE=$(curl -s -o /tmp/dd_pages.html -w '%{http_code}' "$URL")
  echo "  try $i: HTTP $CODE"
  if [ "$CODE" = "200" ]; then
    cmp -s "$SRC" /tmp/dd_pages.html && echo "  원본과 일치" || echo "  ⚠ 원본과 다름(캐시 반영 지연일 수 있음)"
    break
  fi
  sleep 15
done
