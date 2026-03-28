# バックエンド開発者向け 要件定義書
## Obsidian → コーポレートサイト（コラム・ブログ）連携

**作成日**: 2026-03-28
**依頼者**: ぺい
**目的**: Obsidianで書いた記事を `supplys-llc.com` のコラム・ブログに自動反映させる

---

## 現状の確認（調査済み）

コーポレートサイト（supplys-llc.com）のAPIは以下の通りであることを確認済みです。

| 項目 | 内容 |
|------|------|
| バックエンドURL | `https://noah.supplys-llc.com` |
| コラム取得API | `GET /api/corporate/articles` |
| ブログ取得API | `GET /api/corporate/blog` （推定） |
| 記事データ構造 | `id`, `title`, `content`, `tags[]`, `createdAt` |
| 現在の投稿方法 | 管理画面から手動入力のみ |

---

## 依頼内容：記事投稿APIの追加

Obsidianで書いたMarkdownファイルをスクリプトから自動投稿できるよう、以下の**2つのPOSTエンドポイント**を追加してください。

---

### 1. コラム記事投稿

```
POST https://noah.supplys-llc.com/api/corporate/articles
```

#### リクエストヘッダー
```
Content-Type: application/json
Authorization: Bearer {API_KEY}
```

#### リクエストボディ（JSON）
```json
{
  "title": "記事タイトル",
  "content": "# 見出し\n\n本文のMarkdownテキスト...",
  "excerpt": "冒頭100〜150文字の抜粋",
  "tags": ["セールス", "対話力"],
  "createdAt": "2026-03-28T09:00:00+09:00",
  "slug": "article-slug",
  "status": "published"
}
```

#### レスポンス（成功時 200 or 201）
```json
{
  "id": "記事のID",
  "message": "公開しました"
}
```

---

### 2. ブログ記事投稿

```
POST https://noah.supplys-llc.com/api/corporate/blog
```

リクエスト・レスポンス形式はコラムと同じ。

---

## フィールド仕様

| フィールド | 型 | 必須 | 説明 |
|-----------|-----|------|------|
| `title` | string | ✅ | 記事タイトル |
| `content` | string | ✅ | 本文（Markdown形式） |
| `excerpt` | string | | 省略時はcontentの先頭150文字から自動生成 |
| `tags` | string[] | | タグ一覧。フィルター機能に使用 |
| `createdAt` | ISO8601 | | 省略時は現在時刻 |
| `slug` | string | | URL用。省略時はIDで代替 |
| `status` | string | | `"published"` or `"draft"`。省略時は `"published"` |

---

## 認証

**APIキー認証**を希望します。

- リクエストヘッダー: `Authorization: Bearer {API_KEY}`
- APIキーはこちら（ぺい側）で環境変数として管理します
- 管理画面またはサーバー設定でAPIキーを発行・管理してください

---

## Obsidian側のファイル構造（参考）

Obsidianで記事を書く際のフロントマター（ヘッダー情報）は以下の形式です：

**コラム記事の例** (`02_Output/column/記事名.md`)
```markdown
---
title: セールスは売り込みじゃない
date: 2026-03-28
tags:
  - セールス
  - 対話力
---

本文がここに入ります...
```

**ブログ記事の例** (`02_Output/blog/記事名.md`)
```markdown
---
title: 今週の気づき
date: 2026-03-28
tags:
  - 日記
---

本文がここに入ります...
```

これをスクリプトが読み取り、上記APIにPOSTします。

---

## 連携の全体像

```
Obsidian（ローカル）
  ├── 02_Output/column/記事.md  ← コラム記事
  └── 02_Output/blog/記事.md    ← ブログ記事
         ↓ sync_blog.sh 実行（週1・月曜日）
         ↓
  ┌──────────────────────────────────────────┐
  │ POST /api/corporate/articles  → コラム  │
  │ POST /api/corporate/blog      → ブログ  │
  └──────────────────────────────────────────┘
         ↓
supplys-llc.com のコラム・ブログページに表示
```

---

## 代替案：RSSフィード読み込み

POSTエンドポイントの新規開発が難しい場合、以下の代替方法も可能です。

現在 `blog.supplys-llc.com` にQuartzブログを公開しており、RSSフィードが自動生成されています：
```
https://blog.supplys-llc.com/index.xml
```

バックエンドから定期的にこのRSSを読み込み、コラム・ブログに反映する方式でも同等の効果が得られます。この場合、POSTエンドポイントは不要です。

---

## 確認事項

1. `/api/corporate/articles` と `/api/corporate/blog` のPOSTエンドポイントは現在存在しますか？（存在する場合はそのまま利用します）
2. APIキーの発行方法を教えてください
3. Markdownはサーバー側でHTMLに変換しますか？（現在フロントエンド側で変換している場合はそのままでOK）
4. 記事の重複投稿防止（同じslugへの上書き更新）は必要ですか？

---

ご確認・実装よろしくお願いします。
