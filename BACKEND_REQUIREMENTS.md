# バックエンド開発者向け 要件定義書
## コーポレートサイト × Obsidianブログ連携

**作成日**: 2026-03-28
**依頼者**: ぺい
**目的**: Obsidianで書いた記事を `supplys-llc.com` のブログに自動反映させる

---

## 現状

| 項目 | 状況 |
|------|------|
| ブログシステム | コーポレートサイトに `/api/corporate/articles/`・`/api/corporate/blog/` エンドポイントが存在 |
| 現在の投稿方法 | 管理画面から手動入力 |
| 新しい投稿方法 | Obsidianで書いたMarkdownファイルをスクリプトで自動投稿したい |

---

## 要件：記事投稿APIの追加

### 必要なエンドポイント

```
POST /api/corporate/blog/
```

#### リクエスト（JSON）

```json
{
  "title": "記事タイトル",
  "content": "# 見出し\n\n本文のMarkdownテキスト...",
  "excerpt": "記事の冒頭100〜150文字の抜粋",
  "tags": ["対話力", "セールス"],
  "publishedAt": "2026-03-28T09:00:00+09:00",
  "slug": "article-slug-url",
  "status": "published"
}
```

#### フィールド仕様

| フィールド | 型 | 必須 | 説明 |
|-----------|-----|------|------|
| `title` | string | ✅ | 記事タイトル |
| `content` | string | ✅ | 本文（Markdown形式） |
| `excerpt` | string | | 冒頭抜粋。省略時はcontentから自動生成でOK |
| `tags` | string[] | | タグ一覧 |
| `publishedAt` | ISO8601 | | 公開日時。省略時は現在時刻 |
| `slug` | string | | URL用スラッグ。省略時はタイトルから自動生成でOK |
| `status` | string | | `"published"` or `"draft"`。省略時は `"published"` |

#### レスポンス（成功時）

```json
{
  "id": "記事のID",
  "url": "https://supplys-llc.com/article.html?id=xxx",
  "message": "公開しました"
}
```

---

### 認証方式

APIキー認証を希望します。

**リクエストヘッダー**:
```
Authorization: Bearer {API_KEY}
```

- APIキーは管理画面または.envファイルで発行・管理
- キーはこちら（ぺい側）でスクリプトの環境変数として保持します

---

### 記事の更新・削除（あれば便利）

優先度は低いですが、以下もあると助かります：

```
PUT  /api/corporate/blog/{id}   # 記事更新
DELETE /api/corporate/blog/{id} # 記事削除
```

---

## 連携の全体像（参考）

```
Obsidian（ローカル）
  └── 02_Output/blog/記事.md
         ↓ sync_blog.sh 実行（手動・週1）
GitHub（supplys-blogリポジトリ）
  └── GitHub Pages → https://blog.supplys-llc.com  ← まずここで公開
         ↓ （将来的に）APIで同期
https://supplys-llc.com のブログ ← コーポレートサイトにも表示
```

**フェーズ1**（現在）: Obsidian → GitHub Pages（blog.supplys-llc.com）
**フェーズ2**（依頼内容）: 同じ記事をコーポレートサイトのAPIにも自動投稿

---

## 代替案：RSSフィード読み込み

APIの新規開発が難しい場合、以下の代替方法も検討可能です。

GitHub PagesでホストしているQuartzブログは **RSSフィード** を自動生成します：
```
https://blog.supplys-llc.com/index.xml
```

コーポレートサイトのバックエンドから定期的にこのRSSを読み込み、
記事一覧に反映する方式でも同等の効果が得られます。

---

## 質問・確認事項

1. 既存の `/api/corporate/articles/` と `/api/corporate/blog/` のPOSTエンドポイントはすでに存在しますか？
2. 認証方式に制約はありますか？（OAuth、APIキー等）
3. Markdownはサーバー側でHTMLに変換しますか？それともフロントエンド側での変換のままですか？

---

ご確認よろしくお願いします。
