---
title: "Codexに頼んだ仕事が終わったら、Claude Codeに答えが届くようにした"
date: 2026-12-30T21:00:00+09:00
draft: true
description: "Claude CodeからCodexに仕事を頼むと、いつ終わったのかがClaude Codeには分かりません。aiterm-mcpが終わりを見分けて、答えを届ける仕組みと入れ方を書きます。"
tags: ["Claude Code", "Codex", "MCP", "OSS"]
cover:
  image: "cover.png"
---

私は、Claude CodeからCodexに仕事を頼んでいます。そのために作ったのが [aiterm-mcp](https://github.com/kitepon/aiterm-mcp) です。Claude Codeに端末を持たせて、その中でCodexを動かします。AI同士で会話しながら進める使い方は、[7月の記事]({{< relref "aiterm-converse" >}})に書きました。

仕事を頼んだ後に困るのが、終わったかどうかです。Codexが自分の端末で仕事を終えても、Claude Codeには何も伝わりません。何度も画面を読みに行かせると、そのたびにトークンを使います。早く読みすぎると、途中の結果を完成したものとして受け取ってしまいます。

今のaiterm-mcpは、Codexの仕事が終わったことを見分けて、答えをClaude Codeに届けます。この記事では、その見分け方と入れ方を書きます。

## 画面を見ても、終わったとは言い切れない

普通のコマンドなら、終わりは見分けられます。出力が止まって、次のコマンドを打てる状態に戻るからです。

Codexは、仕事が終わった後も端末の中で動き続けて、次の依頼を待ちます。コマンドを打てる状態には戻らないので、同じ見分け方が使えません。

画面の文字を探す方法にも問題があります。以前は、Codexが利用上限で止まったことを、「You've hit your usage limit」という文が端末の記録にあるかどうかで判定していました。この方法だと、Codexが読んだファイルやコマンドの出力に同じ文が入っていても、上限で止まったと判定してしまいます。手元の記録を調べると、そうなる記録が4件ありました。9月28日に、この判定をやめました。

## Codexが自分で書いている記録を読む

最初は、Codexが仕事を終えた時に小さなプログラムを動かして、終わりの合図をファイルに書かせていました。

ところが、この合図が届かなくなる不具合が出ました。合図を書くプログラムは、Node.jsの場所を版の番号まで含めて覚えていました。Node.jsを更新するとその場所が消えて、プログラムが動かなくなったのです。Codexは4分52秒で仕事を終えていたのに、待つ方は600秒の時間切れを繰り返していました。

![8月3日に直した不具合の記録。Codexは4分52秒で仕事を終えたが、合図が届かず、600秒の時間切れまで待っていた。](timeline.png)

同じ時のCodexの記録を調べると、最後の答えのすぐ後に、仕事を終えたという行がありました。Codexは、会話の内容を自分でファイルに書いています。必要な項目を抜き出すと、こういう行です。

```json
{"type":"event_msg","payload":{"type":"task_complete","turn_id":"…","last_agent_message":"…"}}
```

そこで8月3日に、終わりの判定を、この行を読む方法に変えました。合図を書くプログラムは要らなくなりました。

同じCodexに続けて仕事を頼むと、この行は仕事の数だけ増えます。前の仕事の行を今の仕事の終わりと間違えないように、aiterm-mcpは依頼を送る直前に、記録がどこまで書かれていたかを覚えておきます。そこから後ろに書かれた行だけを読みます。

## 失敗で終わった時も知らせる

仕事は、失敗で終わることもあります。

9月3日には、頼まれた仕事をしていたClaude Codeが、混雑のエラー（529）で止まりました。この時は終わりの合図が出ず、頼んだ方は70分待っていました。

Codexは、通信の失敗で止まった時にも「仕事を終えた」という行を書きます。答えは空で、エラーの内容が付いています。以前のaiterm-mcpは、これを空の答えの完了として届けていました。10月7日に、エラーとして届けるように直しました。

今は、次のように分けて知らせます。

| 結果 | 意味 |
| --- | --- |
| `done` | 仕事が終わった |
| `error` | サービスのエラーや通信の失敗で止まった |
| `rate_limited` | 利用上限で止まった |
| `timeout` | 決めた時間の中では、終わりを確かめられなかった |
| `closed` | 端末が閉じられた |

`done` は、Codexが仕事を終えたという意味です。中身が正しいかどうかは、答えを受け取ったClaude Codeが確かめます。

## 答えはClaude Codeに届く

Claude Codeは、こういう形でCodexに仕事を渡します。

```text
agent_launch({
  harness: "codex-cli",
  session_name: "codex1",
  cwd: "/path/to/project",
  prompt: "test/legacy.py のテストを vitest に書き直して"
})
```

渡した後のClaude Codeは、別の作業をしていても、そこで返事を終えていても構いません。Codexが仕事を終えると、aiterm-mcpが答えの本文をClaude Codeに届けます。返事を終えていたClaude Codeは、届いた答えを読んで続きを始めます。

これには、Claude Codeの公式の仕組み（hook）を使っています。この仕組みを入れた時の試験では、裏で45秒待っている間に、Claude Codeが16秒後に別の返事を終えました。その後に届いた答えで、続きも始まりました。

途中で伝えたいことがあれば、`pty_send` で送れます。Codexがまだ作業中なら、今の仕事への追加として渡ります。人が同じ端末を開いて、Codexの様子を見ることもできます。

## 長い出力は短くして渡す

Claude Codeが端末の出力を読む時は、aiterm-mcpが先に短くします。

aiterm-mcp自身のテスト203件を動かした時の出力は、そのままだと約4,292トークンでした。短くすると約607トークンで、約7分の1です。「203件成功、失敗0件」という結果の行は残ります。トークン数は、文字数を4で割った見積もりです。

![203件のテスト結果をClaude Codeに渡す時のトークン数。そのままだと約4,292、aiterm-mcpで短くすると約607。](tokens.png)

短いコマンドには、Claude Codeに元からある機能の方が向いています。`git log --oneline -5` は、元からある機能で約7秒、aiterm-mcpでは約13秒かかりました。送る操作と読む操作が別々だからです。

## 入れ方

先に用意するものは、次の3つです。

- Node.js 18以上
- Claude Code 2.1.259以上
- Codex CLI（ログインを済ませておきます）

端末を保つために、macOSとLinuxではtmux、Windowsではpsmuxを使います。macOSはHomebrew、UbuntuとDebianはapt、Windowsはwingetがあれば、下の `aiterm-setup` が用意します。

```bash
npm install -g aiterm-mcp@latest
aiterm-setup --json
```

結果の `status` が `ready` になったら、Claude Codeを再起動します。`/mcp` を開いて、aitermがつながっていれば準備は終わりです。

最初は、ファイルを書き換えない仕事で試すのがおすすめです。Claude Codeに、こう頼みます。

```text
aitermでCodexを起動して、このフォルダのREADMEを3行で要約するように頼んで。
待っている間は画面を読みに行かず、答えが届いたら私に見せて。
```

答えが自動で届くのは、端末で動かしているClaude Codeです。Claude Desktopのチャットと、Web版は対象外です。

aiterm-mcpはMITライセンスで公開しています。Grok、Cursor、Antigravityにも、同じように仕事を頼めます。できることの一覧は、[Aitermの製品ページ](https://kitepon.dev/products/aiterm/)にあります。

{{< linkcard url="https://github.com/kitepon/aiterm-mcp" title="aiterm-mcp" desc="Claude Codeなどに端末を持たせて、その中でCodexやほかのAIを動かすMCPサーバー。MITライセンス。" site="GitHub" >}}
