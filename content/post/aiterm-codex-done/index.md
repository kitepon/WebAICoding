---
title: "Claude Codeに、切れないSSHとCodexを持たせたかった"
date: 2026-12-30T21:00:00+09:00
draft: true
description: "欲しかったのは、つないだまま使えるSSHと、Claude Codeの下で働く別のAIです。端末を1つ持たせて、両方できるようにしました。aiterm-mcpを作った理由と、今の使い方を書きます。"
tags: ["Claude Code", "Codex", "SSH", "MCP", "OSS"]
cover:
  image: "cover.png"
---

[aiterm-mcp](https://github.com/kitepon/aiterm-mcp) を作り始めた時、欲しいものが2つありました。

1つは、つないだまま使えるSSHです。もう1つは、Claude Codeの下で働いてくれる別のAIです。

そこで、Claude Codeに端末を1つ持たせました。これで両方できるようになりました。

## SSHを、つないだままにしたかった

私は、自宅のサーバーの世話をClaude Codeに任せています。

Claude Codeは、コマンドを1つ打つたびにSSHでつなぎ直していました。10個打てば、10回ログインします。さっき移動したフォルダも、次のコマンドでは元に戻っています。

短い間に何度もログインするので、サーバーはそれを攻撃だと判断しました。私は、自分のサーバーに入れなくなりました。

aiterm-mcpは、端末を1つ開いたままにします。SSHでつなぐのは最初の1回で済みます。その後は、人がターミナルを開いて作業する時と同じように使えます。

![前は、コマンドを1つ打つたびにつなぎ直していました。今は、1回つないだら、そのまま使えます。](ssh.png)

## Codexに、Claude Codeを手伝ってほしかった

開いたままの端末では、会話しながら使う道具も動きます。Codexもその1つです。Claude Codeが自分の端末でCodexを起動して、仕事を頼めます。

6月に、[rpgdev](https://github.com/kitepon/rpgdev) を作っていました。AIの作業を、RPGの戦闘画面にして見せるアプリです。プログラムはClaude Codeに書かせて、絵や曲はCodexに作らせたいと思っていました。

2つのAIを横に並べると、私が間に立って「それはCodexの担当」「そこはClaudeに戻して」と振り分けることになります。

それで、CodexをClaude Codeの下に置きました。Claude Codeが「この敵の絵を描け」と頼み、できた絵を受け取ってゲームに組み込みます。私は「rpgdev作って」と頼んで、あとは眺めていられました。

![Claude Codeに頼まれて、Codexが描いた敵です。](boss.png)

今は、Grok、Cursor、Antigravityにも同じように頼めます。

## 終わったら、答えが届くようにした

Codexは仕事を終えると、自分の画面に答えを出します。頼んだClaude Codeは、終わったことに気づきません。人が「終わったよ」と教えるか、Claude Codeが何度も画面を見に行く必要がありました。

そこで、終わったら答えがClaude Codeに届くようにしました。待つ間、Claude Codeは別の仕事を進められます。休んでいても、答えが届けば続きを始めます。

![前は、だれかがCodexの画面を見張っていました。今は、終わると答えが届きます。](reply.png)

途中で止まった時も知らせが来ます。9月に、仕事を頼まれたAIが混雑のエラーで止まり、頼んだAIがそれを知らずに70分待っていたことがありました。今は、エラーや利用上限で止まると、止まったと届きます。

## 試してみる

Node.js 18以上と、ログインを済ませたClaude CodeとCodexを用意して、この2行を打ちます。

```bash
npm install -g aiterm-mcp@latest
aiterm-setup --json
```

結果に `"status": "ready"` と出たら、Claude Codeを再起動します。

SSHを使うなら、こう頼みます。

> aitermで端末を開いて、自宅のサーバーにSSHでつないで。つないだまま、ディスクの空きと、動いているコンテナを見て。

Codexに任せるなら、こう頼みます。

> aitermでCodexを起動して、このフォルダのREADMEを3行にまとめてもらって。答えが届いたら見せて。

答えが自動で届くのは、端末で動かすClaude Codeの2.1.259以上です。Claude Desktopのチャットと、Web版では届きません。

aiterm-mcpは無料で使えます。くわしいことは、[Aitermのページ](https://kitepon.dev/products/aiterm/)に書いてあります。

{{< linkcard url="https://github.com/kitepon/aiterm-mcp" title="aiterm-mcp" desc="Claude Codeなどに端末を持たせて、SSHも、Codexやほかのエージェントも、その中で動かすMCPサーバー。MITライセンス。" site="GitHub" >}}
