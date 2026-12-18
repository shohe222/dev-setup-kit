# 開発セットアップキット（Windows + Claude Code）

Windows に開発環境（Git / GitHub CLI / Node.js / Python 3.13 / Zed / Antigravity CLI）をそろえて、
Claude Code・GitHub・Gemini を使える状態にするキットです。

## 使い方（1 行貼るだけ）
1. Claude デスクトップアプリを入れてログインし、左上で「Code」を選ぶ
2. エクスプローラーで `C:\dev` フォルダを作る
3. 「新規作成」で `C:\dev` を選んでセッションを始め、次の 1 行を送る

```
https://github.com/shohe222/dev-setup-kit の SETUP.md の手順でセットアップして
```

Claude がキットを取ってきて、確認しながら順番に進めます。
途中の管理者確認（「はい」）、GitHub・Google のログイン、Git に使う名前とメールの指定は、ご自身で行います。

## くわしいガイド
ダウンロードした中の `README.html` をブラウザで開いてください（入る道具、自分でやる操作、つまずきやすい所）。

## 中身
| ファイル | 役割 |
|---|---|
| `SETUP.md` | Claude が実行する手順 |
| `CLAUDE.md` | Claude が守ること |
| `README.html` | 人が読むガイド |
| `auto-update/` | 毎週月曜 12:00 に道具を最新版にするスクリプト |
| `skills/gemini-check/` | Claude から Gemini に確認させるスキル |
| `templates/` | CLAUDE.md のひな形 |

情報は 2026 年 12 月時点のものです。
