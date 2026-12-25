# セットアップ手順（Claude が実行する）

キットのフォルダ（この SETUP.md がある場所）を `$KIT` と書きます。
公開場所：https://github.com/shohe222/dev-setup-kit
PowerShell で実行し、インストール後は毎回 PATH を読み直してください。

```powershell
$env:Path = [Environment]::GetEnvironmentVariable('Path','Machine') + ';' + [Environment]::GetEnvironmentVariable('Path','User')
```

---

## 0-A. キットを手元に用意する（URL からこの手順を読んだ場合）
この SETUP.md を GitHub の URL から読んでいて、PC にキットのフォルダがない場合は、先にキット一式を取ってくる。Git がまだなくてもできる方法：

```powershell
New-Item -ItemType Directory -Force -Path C:\dev | Out-Null
$zip = Join-Path $env:TEMP 'dev-setup-kit.zip'
Invoke-WebRequest -Uri 'https://github.com/shohe222/dev-setup-kit/archive/refs/heads/main.zip' -OutFile $zip -UseBasicParsing
Expand-Archive -Path $zip -DestinationPath C:\dev -Force
if (Test-Path C:\dev\dev-setup-kit) { 'C:\dev\dev-setup-kit はすでにあります。中身を確認して、上書きするかユーザーに聞く' }
else { Rename-Item C:\dev\dev-setup-kit-main dev-setup-kit }
Get-ChildItem C:\dev\dev-setup-kit -Recurse -File | Select-Object -ExpandProperty FullName
```

- 取ってきたら `$KIT = C:\dev\dev-setup-kit` として、その中の CLAUDE.md の「守ること」も読んでから先へ進む。
- 取ってきたファイルの中身（特に `auto-update\*.ps1`）は、実行する前に読んで、この手順書の説明と合っているか確かめる。

## 0. 事前確認
- `winget --version` が動くか。動かなければ、Microsoft Store の「アプリ インストーラー」を更新してもらう。
- `C:\dev` があるか。なければ作る。
- `winget list` で、下の 6 つのうち入っているものを調べ、ユーザーに一覧で見せる。

## 1. 開発ツールを入れる（winget）
入っていないものだけ、1 つずつ入れる。途中で管理者確認（UAC）が出たら「はい」を押すよう、最初に伝えておく。

| 名前 | winget ID |
|---|---|
| Git | `Git.Git` |
| GitHub CLI | `GitHub.cli` |
| Node.js LTS | `OpenJS.NodeJS.LTS` |
| Python 3.13 | `Python.Python.3.13` |
| Zed | `ZedIndustries.Zed` |
| Antigravity CLI | `Google.AntigravityCLI` |

```powershell
winget install --id <ID> -e --silent --accept-package-agreements --accept-source-agreements --disable-interactivity
```

- 終了コード 0 なら成功。失敗したら原因を調べる（よくある例：GitHub 側の一時的な不調で 504 → 数十分おいて再試行）。
- 終わったら PATH を読み直し、バージョンを一覧で見せる：
  `git --version` / `gh --version` / `node --version` / `npm --version` / `py -3.13 --version` / `zed --version` / `agy --version`

## 2. Git の初期設定
すでに設定があれば（`git config --global --list`）それを見せて、変えるか聞く。

- `user.name` と `user.email` は**ユーザーに聞いて**決める。
  - メールは GitHub で公開される。隠したい場合は GitHub の Settings → Emails にある `数字+ユーザー名@users.noreply.github.com` を勧める。
- 次は既定で設定してよい：
  ```powershell
  git config --global init.defaultBranch main
  git config --global core.autocrlf true
  ```

## 3. GitHub にログイン
- GitHub アカウントがなければ、github.com/signup で作ってもらう（パスワード・認証コードはユーザーが入力）。
- `gh auth login` は対話式なので、ユーザーのターミナルタブで実行する：
  ```powershell
  gh auth login --hostname github.com --git-protocol https --web
  ```
  - `Authenticate Git with your GitHub credentials?` → Enter
  - ワンタイムコードが出たら Enter でブラウザを開き、コードを入力して Authorize。
  - **ユーザーにはターミナルをクリックしてからキーを押すよう伝える**（チャット欄に打っても届かない）。
- 終わったら `gh auth status` で確認し、`gh auth setup-git` で Git の認証に gh を使う設定にする（push のたびのログインを防ぐ）。

## 4. Antigravity CLI（Gemini）にログイン
- `agy` をユーザーのターミナルタブで起動 → `Google OAuth` → ブラウザでログイン → 表示されたコードをターミナルに貼る。
  - Gemini の有料プランを使う場合は、**有料プランを契約した Google アカウント**を選ぶ。ブラウザが別アカウントを自動で選ぶときは、ログイン用 URL をシークレットウィンドウで開く。
  - 起動画面の 2 行目にアカウント名とプラン（例：`Starter Quota` は無料枠）が出る。
  - アカウントを切り替えるときは agy の入力欄で `/logout`。
- `token exchange failed ... oauth2.googleapis.com` で失敗する場合：
  - `curl.exe -s -o NUL -w "%{http_code}" --max-time 10 https://oauth2.googleapis.com/token` が `000`（タイムアウト）なら、その回線から Google の一部アドレスに届いていない。スマホのテザリングなど別の回線でログインしてもらう。
- ログイン後の確認（ログイン手続きが終わってから実行する）：
  ```powershell
  agy -p "接続OK とだけ返してください" --print-timeout 60s
  ```
- 参考：Gemini CLI（`@google/gemini-cli`）は 2026 年 6 月から個人アカウントでは使えないため入れない。
- agy の既定は Auto モード（確認なしで編集・コマンド実行）。慣れるまでは Shift+Tab で plan などに切り替えるよう伝える。

## 5. Claude 用の共通ルール（CLAUDE.md）
- `%USERPROFILE%\.claude\CLAUDE.md` がなければ、`$KIT\templates\global-CLAUDE.md` をコピーしてよいか聞き、了承があればコピーする。
- すでにあれば中身を見せ、追記したいことがあるか聞くだけにする（上書きしない）。

## 6. Gemini に確認させるスキル（gemini-check）
- `$KIT\skills\gemini-check\` を `%USERPROFILE%\.claude\skills\gemini-check\` にコピーする（同名があれば上書きせず聞く）。
- 使い方を伝える：「Gemini に確認して」「最後の確認して」と頼むか `/gemini-check`。
- 4 でログインできていれば、短い文章で 1 回試して結果を見せる。

## 7. 自動アップデート（毎週月曜 12:00）
**タスク スケジューラに登録する前に、ユーザーの了承をとる。**（最上位の特権で週 1 回 winget を動かすこと、登録時に管理者確認が 1 回出ることを説明する）

1. `$KIT\auto-update\` の 2 ファイルを `C:\dev\自動アップデート\` にコピーする。
2. Windows PowerShell 5.1 は BOM なし UTF-8 の日本語を読めないので、BOM 付きか確認し、なければ付け直す。構文チェックもする：
   ```powershell
   $f = 'C:\dev\自動アップデート\update-tools.ps1'
   $b = [IO.File]::ReadAllBytes($f); $b[0] -eq 0xEF
   $errs=$null; [Management.Automation.Language.Parser]::ParseFile($f,[ref]$null,[ref]$errs) | Out-Null; $errs.Count
   ```
3. 管理者として登録する：
   ```powershell
   $u = "$env:USERDOMAIN\$env:USERNAME"
   Start-Process powershell.exe -Verb RunAs -Wait -ArgumentList @('-NoProfile','-ExecutionPolicy','Bypass','-File','"C:\dev\自動アップデート\register-task.ps1"','-UserId',"`"$u`"")
   ```
   - Antigravity CLI はユーザー用に入るアプリなので、管理者権限の winget では更新できない（終了コード -1978335107）。`update-tools.ps1` はこのアプリだけ、一時タスクを使って通常権限で更新する。
4. 一度動かして結果を見せる：
   ```powershell
   Start-ScheduledTask -TaskName '開発ツール自動アップデート'
   # 終わるまで待ってから
   Get-Content 'C:\dev\自動アップデート\最新の結果.txt' -Encoding UTF8
   ```

## 8. 最後の確認
次を一覧にして見せ、足りないものと次にやることを伝える。
- 7 つの道具のバージョン（git, gh, node, npm, python, zed, agy）
- `git config --global --list` の名前・メール・defaultBranch・autocrlf
- `gh auth status`
- agy の起動画面のアカウント（ユーザーに見てもらう）
- `Get-ScheduledTask -TaskName '開発ツール自動アップデート' | Get-ScheduledTaskInfo` の次回実行日時

## 9. その後の使い方（ユーザーに伝える）
- 用事ごとに `C:\dev` の下にフォルダを作り、Claude アプリの「新規作成」でそのフォルダを選んで始める。
- フォルダごとのルールは、そのフォルダに CLAUDE.md を置く（例：`$KIT\templates\project-CLAUDE.md`）。上の階層の CLAUDE.md も重ねて読まれる。
- 大事なデータは C:\dev だけに置かず、OneDrive や Google ドライブにもコピーを残す（C:\dev はクラウドに同期されない）。
