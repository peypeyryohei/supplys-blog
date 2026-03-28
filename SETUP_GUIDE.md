# ブログ公開 セットアップ手順書

## 全体の流れ

```
[今ここ] ローカルにQuartz設定済み
    ↓
STEP 1: GitHubにリポジトリを作る
    ↓
STEP 2: ローカルからGitHubに送る（push）
    ↓
STEP 3: GitHub Pagesを有効にする
    ↓
STEP 4: DNSにCNAMEを設定する（blog.supplys-llc.com）
    ↓
[完成] ブログが公開される！
```

---

## STEP 1: GitHubにリポジトリを作る

1. https://github.com にアクセスしてログイン

2. 右上の「**+**」ボタン → 「**New repository**」をクリック

3. 以下のように入力：
   - **Repository name**: `supplys-blog`
   - **Visibility**: `Public`（GitHub Pagesの無料利用に必要）
   - **「Initialize this repository」のチェックは入れない**（重要）

4. 「**Create repository**」をクリック

5. 次の画面に表示される「**…or push an existing repository from the command line**」の
   コマンドをメモしておく（例：`git remote add origin https://github.com/あなたのユーザー名/supplys-blog.git`）

---

## STEP 2: ローカルからGitHubに送る

ターミナルを開いて、以下を順番に実行してください。

```bash
# supplys-blogフォルダに移動
cd ~/Documents/supplys-blog

# Gitの初期化（まだの場合）
git init

# 全ファイルをステージング
git add -A

# 最初のコミット
git commit -m "ブログ初期設定"

# メインブランチ名を main に設定
git branch -M main

# GitHubと接続（★ここのURLはGitHubのページに表示されたものに変える）
git remote add origin https://github.com/あなたのユーザー名/supplys-blog.git

# GitHubに送る
git push -u origin main
```

> **補足**: `あなたのユーザー名` の部分はGitHubのユーザー名に変えてください。

---

## STEP 3: GitHub Pagesを有効にする

1. https://github.com/あなたのユーザー名/supplys-blog にアクセス

2. 上部タブの「**Settings**」をクリック

3. 左メニューの「**Pages**」をクリック

4. **Source** の欄：
   - 「**GitHub Actions**」を選択する

5. 少し待つと（1〜3分）、自動的にビルドが始まります。

---

## STEP 4: DNSにCNAMEを設定する

この設定だけは**supplys-llc.comのDNS管理画面**（ドメイン管理会社）で行います。

設定する内容：
| タイプ | ホスト名 | 値 |
|--------|---------|-----|
| CNAME | `blog` | `あなたのGitHubユーザー名.github.io` |

> **例**: GitHubユーザー名が `pey-supplys` の場合
> → ホスト名: `blog`、値: `pey-supplys.github.io`

設定後、最大で1時間程度で `https://blog.supplys-llc.com` が使えるようになります。

---

## 記事を投稿する方法（セットアップ後）

### 通常の投稿フロー

1. **Obsidianで記事を書く**
   保存場所: `02_Output/blog/記事タイトル.md`

2. **記事の先頭に以下を書く**（フロントマターと言います）
   ```
   ---
   title: 記事タイトル
   date: 2026-03-28
   tags:
     - 対話力
     - セールス
   ---
   ```

3. **ターミナルでスクリプトを実行する**
   ```bash
   cd ~/Documents/supplys-blog
   ./sync_blog.sh
   ```

4. **数分後にブログに反映される**
   https://blog.supplys-llc.com

---

## 下書き（非公開）にしたいとき

フロントマターに `draft: true` を追加するだけ。

```
---
title: まだ出したくない記事
date: 2026-03-28
draft: true
---
```

スクリプト実行時にスキップされ、公開されません。

---

## ターミナルの開き方（Mac）

1. キーボードで `⌘ + スペース`
2. 「ターミナル」と入力してEnter
3. 黒い画面が開いたらOK

---

## よくあるトラブル

**Q: pushしたのにサイトが更新されない**
A: GitHubの「Actions」タブでビルドが完了しているか確認してください。緑のチェックマークがつけば完了です。

**Q: エラーが出た**
A: エラーメッセージをそのままぺいさんに共有（またはスクリーンショット）してください。

---

## まとめ：毎週の運用フロー

```
月曜日：Obsidianで記事を書く（02_Output/blog/に保存）
         ↓
ターミナルで ./sync_blog.sh を実行（30秒）
         ↓
数分後にブログ公開完了！
```
