---
name: gemini-check
description: Gemini（Antigravity CLI の agy）にセカンドオピニオンや最後の確認をさせる。「Geminiに確認して」「Geminiにも聞いて」「最後の確認」「ダブルチェック」「別のAIの意見」と言われたら使う。Claude が作った文章・コード・計算の見直しに使う。
---

# Gemini に確認させる（gemini-check）

Antigravity CLI（`agy`）を読み取り専用の plan モードで 1 回だけ呼び、Gemini の意見をもらう。
前提：ユーザーが agy に自分の Google アカウントでログイン済み。

## 手順

1. **確認してほしい内容をファイルに書く。**
   - 置き場所：作業中のフォルダに `_作業用\` があればそこ、なければセッションの scratchpad。
   - ファイル名例：`gemini-check-入力.md`
   - 中身：何を確認してほしいか（観点）＋ 対象の文章・コード・数値。秘密情報（パスワード、APIキー、個人情報）は入れない。

2. **agy を呼ぶ（PowerShell）。** 認証画面で止まったときに備え、必ず時間制限付きで実行する。

   ```powershell
   $env:Path = [Environment]::GetEnvironmentVariable('Path','Machine') + ';' + [Environment]::GetEnvironmentVariable('Path','User')
   $in  = '<手順1のファイルの絶対パス>'
   $dir = Split-Path $in
   $out = Join-Path $dir 'gemini-check-結果.md'
   $err = Join-Path $dir 'gemini-check-エラー.txt'
   $prompt = "次のファイルを読み、書かれた観点で確認してください。問題点・誤り・改善案を日本語で箇条書きにし、根拠も書いてください。問題がなければそう書いてください。ファイルは変更しないこと: $in"
   $p = Start-Process -FilePath agy -WorkingDirectory $dir -NoNewWindow -PassThru `
        -ArgumentList '-p', ('"' + $prompt + '"'), '--mode', 'plan', '--print-timeout', '240s' `
        -RedirectStandardOutput $out -RedirectStandardError $err
   if (-not $p.WaitForExit(300000)) { $p.Kill(); 'タイムアウト' }
   Get-Content $out -Encoding UTF8
   Get-Content $err -Encoding UTF8 | Select-Object -First 5
   ```

   - `--mode plan`：Gemini にファイルを書き換えさせない。
   - 上位モデルを使いたいときは `agy models` で一覧を見て、`'--model', '<モデル名>'` を ArgumentList に足す。

3. **結果をユーザーに伝える。**
   - Gemini の指摘を要約し、Claude として「同意する点」「同意しない点（理由つき）」に分ける。
   - Gemini の指摘を鵜呑みにしない。事実確認が必要なものはその旨を書く。
   - 指摘を反映するかどうかはユーザーに確認してから直す。

## うまくいかないとき

- **`Authentication required` が出る**：ログインが切れている。自分でログインせず、ユーザーに次を伝える。
  - ターミナルで `agy` を起動 → Google OAuth → ブラウザでログイン → 表示されたコードをターミナルに貼る。
  - `token exchange failed` で失敗する場合、その回線から Google の認証サーバーに届いていないことがある。スマホのテザリングなど別の回線で試してもらう。
- **ログインの手続き中は agy を呼ばない。** 別のログインが始まってコードが食い違う。
- **出力が空**：エラーファイルの内容をユーザーに見せる。
