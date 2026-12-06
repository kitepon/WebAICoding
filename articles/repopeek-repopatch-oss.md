---
title: "Geminiアプリから安全にPRを作るため、読み書き分離のGitHub MCP「RepoPeek」「RepoPatch」をOSS公開します"
emoji: "🔭"
type: "tech"
topics: ["oss", "mcp", "github", "gemini", "個人開発"]
published: true
---

:::message
この記事は [Claude Code 始めました](https://kitepon.dev/blog/) からの転載です。
:::

Antigravity（Neonなど）で開発を続けていると、どうしてもレートリミットに当たります。一方で、Geminiアプリの利用枠はAntigravityとは別枠になっています。それなら、Geminiアプリから自分のリポジトリを読んで改良提案のプルリクエスト（PR）まで作れたらお得だと考え、試してみることにしました。

最初は公式のGitHub MCPサーバー（AIから外部ツールを呼ぶための共通規格に対応した接続サーバー）をGeminiへつないで動かしました。実際に使ってみると、GeminiのカスタムMCPコネクタではファイル本文が欠けて読めない場面があり、大きなファイルを書き換える時も出力が長くなりすぎて最後まで通らない問題に当たりました。

そこで、読み取り専用の「[RepoPeek](https://github.com/kitepon/repopeek-mcp)」と書き込み専用の「[RepoPatch](https://github.com/kitepon/repopatch-mcp)」を2つの小さなMCPサーバーとして作り、v0.1.0をMITライセンスで公開します。

## なぜ読み取りと書き込みを2つのサーバーに分けたか

公式のGitHub MCPサーバーは1つのサーバーに50以上のツールが入っており、読み取りも書き込みも同じ認証トークン（PAT）を共有します。AIとの会話の多くはコードを読んで相談する場面なので、普段の会話に書き込み権限まで渡しておく理由はありません。

そこで、役割を2つのサーバーと2種類のトークンに分けました。

- **RepoPeek（読み取り専用・5ツール）**：読み取り専用のトークン、または公開リポジトリのクローンを使います。書き込みツールは一つも入っていません。
- **RepoPatch（書き込み専用・5ツール）**：書き込み用のトークンを使い、ブランチ作成・差分コミット・プルリクエスト作成を担当します。編集が必要な時につなぎます。

ツール数をそれぞれ5つに絞っているため、サーバーの中身も監査しやすい大きさに収まっています。

## 読み取り専用のRepoPeek：素のテキストで返し、Geminiでも欠けずに読む

![RepoPeek（repopeek-mcp）の概要。読み取り専用の5ツールをbare git上で動かし、すべて素のテキストで返します。](https://kitepon.dev/blog/post/repopeek-repopatch-oss/repopeek-overview.png)
*RepoPeek（repopeek-mcp）の概要。読み取り専用の5ツールをbare git上で動かし、すべて素のテキストで返します。*

公式のMCPサーバーをGeminiのカスタムMCPコネクタへつないだ時に困ったのは、ファイル本文がMCPの `resource` ブロック形式で返るとGeminiで本文が抜けてしまう点です。

RepoPeekでは、エラーを含めてすべてのツール応答を素のテキスト（`type: "text"`）に統一しました。これにより、GeminiのカスタムMCPコネクタから呼んでもファイルの中身が欠けずに届きます。

読み取り元には作業ツリーを持たない裸のGitリポジトリ（bare git）を使い、シェルを介さずにGitコマンドを実行します。用意したツールは次の5つです。

- `list_repos`：許可されたリポジトリの一覧とデフォルトブランチを返す
- `list_files`：秘密ファイルや依存パッケージのディレクトリを除いたファイル一覧を返す
- `read_file`：行番号付きでファイルを読む（`start_line` と `end_line` で範囲指定に対応）
- `read_files`：複数ファイルを1回の呼び出しでまとめて読む（合計文字数の上限付き）
- `grep`：`git grep` でリポジトリ内を検索する

安全面では、環境変数 `ALLOWED_REPOS` に書いたリポジトリ以外はすべて拒否するホワイトリスト方式にしました。`.env` や鍵ファイルのような秘密情報のパスは一覧にも読み取り結果にも出ません。

## 書き込み専用のRepoPatch：サーバーで差分を当て、1コミットで安全にPRを作る

![RepoPatch（repopatch-mcp）の概要。サーバーでの差分適用とブランチ保護、Draft PR既定を備えた書き込み専用の5ツールです。](https://kitepon.dev/blog/post/repopeek-repopatch-oss/repopatch-overview.png)
*RepoPatch（repopatch-mcp）の概要。サーバーでの差分適用とブランチ保護、Draft PR既定を備えた書き込み専用の5ツールです。*

書き込みで困ったのは、大きなファイルの編集です。公式のGitHub MCPサーバーの `push_files` や `create_or_update_file` は、数行を直したい時でもAIにファイル全量を出力させる仕組みです。ファイルが大きいとAIの出力上限に引っかかり、途中で切れたり複数回のプッシュに分かれたりします。

RepoPatchでは、AIから `old_text` と `new_text` の差分を受け取り、サーバーで対象ファイルに当ててからGitHubのGit Data APIでコミットする仕組みにしました。

- **一意一致の検証**：`old_text` がファイル内でちょうど1か所だけ一致することをサーバーで確かめてから書き換えます。意図しない場所の置換を防げます。
- **複数ファイルの1コミット反映**：編集・新規作成・削除をまとめて1つのコミットとしてプッシュします。実際の運用でも、67.5KBのファイルの編集を1コミットで問題なく反映できることを確かめました。

また、書き込み権限を渡すからこそ、AIのプロンプト任せにせずサーバーで固定の安全制限を入れています。

- `main`、`master`、およびリポジトリの現在のデフォルトブランチへの直接プッシュを拒否する
- 強制プッシュを常に無効（`force: false` 固定）にする
- 秘密情報のパスへの書き込みを拒否し、1コミットあたりのファイル数とサイズに上限を設ける
- プルリクエストは既定で下書き（Draft PR）として作成する

用意したツールは次の5つです。

- `list_repos`：許可されたリポジトリの一覧を返す
- `create_branch`：デフォルトブランチ等から新しい作業ブランチを作る
- `patch_files`：差分編集・作成・削除を1コミットにまとめてプッシュする
- `create_pull_request`：プルリクエストを作成する（既定でDraft）
- `update_pull_request`：既存のプルリクエストのタイトル・本文・ベースブランチを更新する

## 導入方法と公開リポジトリ

どちらもTypeScriptとNode.js 20以上で動き、外部データベースは不要です。通信方式はStreamable HTTP（`/mcp`）に対応しており、BearerトークンのSHA-256照合に加えて、OAuth 2.1（DCR・PKCE S256）での接続も備えています。

Docker Composeの設定を同梱しているため、リポジトリをクローンして `docker-compose.override.yml` に許可リポジトリとトークン情報を書き、`docker compose up -d --build` を実行すればすぐに動きます。

ソースコードとツール仕様、設計図はMITライセンスでGitHubに公開しています。

- **RepoPeek（読み取り専用・v0.1.0）**：[kitepon/repopeek-mcp](https://github.com/kitepon/repopeek-mcp)（[リリースノート](https://github.com/kitepon/repopeek-mcp/releases/tag/v0.1.0)）
- **RepoPatch（書き込み専用・v0.1.0）**：[kitepon/repopatch-mcp](https://github.com/kitepon/repopatch-mcp)（[リリースノート](https://github.com/kitepon/repopatch-mcp/releases/tag/v0.1.0)）

AIにリポジトリを読ませたい場面ではRepoPeekをつなぎ、編集とPR作成まで任せたい時にRepoPatchを足す形にすると、権限も出力もすっきり扱えます。気になる方はぜひ試してみてください。
