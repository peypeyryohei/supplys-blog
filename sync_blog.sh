#!/bin/bash
# ============================================================
# sync_blog.sh
# Obsidianの02_Output/blog/    → content/posts/
# Obsidianの02_Output/column/  → content/column/
# に同期してGitHubにpushするスクリプト
#
# 使い方:
#   ./sync_blog.sh              # 同期してpush
#   ./sync_blog.sh --dry-run    # 実際には何もせず確認だけ
# ============================================================

set -e

# ---- 設定 ----
OBSIDIAN_BLOG_DIR="/Users/ryohei/Documents/Obsidian_pey/02_Output/blog"
OBSIDIAN_COLUMN_DIR="/Users/ryohei/Documents/Obsidian_pey/02_Output/column"
QUARTZ_DIR="$(cd "$(dirname "$0")" && pwd)"
QUARTZ_POSTS_DIR="${QUARTZ_DIR}/content/posts"
QUARTZ_COLUMN_DIR="${QUARTZ_DIR}/content/column"
DRY_RUN=false

# ---- 引数処理 ----
if [[ "$1" == "--dry-run" ]]; then
  DRY_RUN=true
  echo "[DRY RUN] 実際のファイル操作・pushは行いません"
fi

echo "=============================="
echo "  Obsidian → ブログ 同期開始"
echo "=============================="

# ---- フォルダ準備 ----
if [[ "$DRY_RUN" == false ]]; then
  mkdir -p "$QUARTZ_POSTS_DIR"
  mkdir -p "$QUARTZ_COLUMN_DIR"
fi

# ---- 同期関数 ----
sync_folder() {
  local SRC_DIR="$1"
  local DST_DIR="$2"
  local LABEL="$3"

  echo ""
  echo "【${LABEL}】"
  echo "  元: $SRC_DIR"
  echo "  先: $DST_DIR"

  if [[ ! -d "$SRC_DIR" ]]; then
    echo "  フォルダなし → スキップ"
    return
  fi

  local FILE_COUNT
  FILE_COUNT=$(find "$SRC_DIR" -maxdepth 1 -name "*.md" | wc -l | tr -d ' ')
  echo "  対象ファイル: ${FILE_COUNT}件"

  if [[ "$FILE_COUNT" -eq 0 ]]; then
    echo "  記事なし"
    return
  fi

  # 既存ファイルをクリア
  if [[ "$DRY_RUN" == false ]]; then
    find "$DST_DIR" -name "*.md" -delete
  fi

  local COPIED=0
  local SKIPPED=0

  while IFS= read -r -d '' file; do
    local filename
    filename=$(basename "$file")

    # draft: true はスキップ
    if grep -q "^draft: true" "$file" 2>/dev/null; then
      echo "  スキップ(下書き): $filename"
      SKIPPED=$((SKIPPED + 1))
      continue
    fi

    # publish: false はスキップ
    if grep -q "^publish: false" "$file" 2>/dev/null; then
      echo "  スキップ(非公開): $filename"
      SKIPPED=$((SKIPPED + 1))
      continue
    fi

    echo "  コピー: $filename"
    if [[ "$DRY_RUN" == false ]]; then
      cp "$file" "$DST_DIR/$filename"
    fi
    COPIED=$((COPIED + 1))

  done < <(find "$SRC_DIR" -maxdepth 1 -name "*.md" -print0)

  echo "  完了: ${COPIED}件コピー / ${SKIPPED}件スキップ"
}

# ---- 同期実行 ----
sync_folder "$OBSIDIAN_BLOG_DIR"   "$QUARTZ_POSTS_DIR"  "ブログ記事"
sync_folder "$OBSIDIAN_COLUMN_DIR" "$QUARTZ_COLUMN_DIR" "コラム記事"

# ---- Gitにコミット＆push ----
if [[ "$DRY_RUN" == false ]]; then
  cd "$QUARTZ_DIR"

  if git diff --quiet && git diff --cached --quiet; then
    echo ""
    echo "変更なし。pushをスキップします。"
    exit 0
  fi

  echo ""
  echo "GitHubにpush中..."
  git add -A
  git commit -m "ブログ更新: $(date '+%Y-%m-%d %H:%M')"
  git push origin main

  echo ""
  echo "=============================="
  echo "  完了！数分後にサイトに反映されます"
  echo "  https://blog.supplys-llc.com"
  echo "=============================="
else
  echo ""
  echo "[DRY RUN] 実際のpushはしていません"
fi
