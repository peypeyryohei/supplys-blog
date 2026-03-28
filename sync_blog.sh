#!/bin/bash
# ============================================================
# sync_blog.sh
# Obsidianの02_Output/blog/ → Quartz content/ へ同期して
# GitHubにpushするスクリプト
#
# 使い方:
#   ./sync_blog.sh              # 同期してpush
#   ./sync_blog.sh --dry-run    # 実際には何もせず確認だけ
# ============================================================

set -e

# ---- 設定 ----
OBSIDIAN_BLOG_DIR="/Users/ryohei/Documents/Obsidian_pey/02_Output/blog"
QUARTZ_DIR="$(cd "$(dirname "$0")" && pwd)"
QUARTZ_CONTENT_DIR="${QUARTZ_DIR}/content"
DRY_RUN=false

# ---- 引数処理 ----
if [[ "$1" == "--dry-run" ]]; then
  DRY_RUN=true
  echo "[DRY RUN] 実際のファイル操作・pushは行いません"
fi

echo "=============================="
echo "  Obsidian → ブログ 同期開始"
echo "=============================="
echo "元フォルダ : $OBSIDIAN_BLOG_DIR"
echo "先フォルダ : $QUARTZ_CONTENT_DIR"
echo ""

# ---- 元フォルダの存在確認 ----
if [[ ! -d "$OBSIDIAN_BLOG_DIR" ]]; then
  echo "エラー: Obsidianのblogフォルダが見つかりません"
  echo "  → $OBSIDIAN_BLOG_DIR"
  exit 1
fi

# ---- MDファイルの件数確認 ----
FILE_COUNT=$(find "$OBSIDIAN_BLOG_DIR" -name "*.md" | wc -l | tr -d ' ')
echo "公開対象のMarkdownファイル: ${FILE_COUNT}件"

if [[ "$FILE_COUNT" -eq 0 ]]; then
  echo "公開するファイルがありません。02_Output/blog/ にノートを置いてください。"
  exit 0
fi

# ---- index.md以外のcontentをいったんクリア ----
if [[ "$DRY_RUN" == false ]]; then
  find "$QUARTZ_CONTENT_DIR" -name "*.md" ! -name "index.md" -delete
fi

# ---- ファイルコピー（draft: trueのものは除外）----
COPIED=0
SKIPPED=0

while IFS= read -r -d '' file; do
  filename=$(basename "$file")

  # draft: true が含まれているファイルはスキップ
  if grep -q "^draft: true" "$file" 2>/dev/null; then
    echo "  スキップ(下書き): $filename"
    SKIPPED=$((SKIPPED + 1))
    continue
  fi

  # publish: false が含まれているファイルはスキップ
  if grep -q "^publish: false" "$file" 2>/dev/null; then
    echo "  スキップ(非公開): $filename"
    SKIPPED=$((SKIPPED + 1))
    continue
  fi

  echo "  コピー: $filename"
  if [[ "$DRY_RUN" == false ]]; then
    cp "$file" "$QUARTZ_CONTENT_DIR/$filename"
  fi
  COPIED=$((COPIED + 1))

done < <(find "$OBSIDIAN_BLOG_DIR" -name "*.md" -print0)

echo ""
echo "コピー完了: ${COPIED}件 / スキップ: ${SKIPPED}件"

# ---- Gitにコミット＆push ----
if [[ "$DRY_RUN" == false ]]; then
  cd "$QUARTZ_DIR"

  # 変更がなければ終了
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
