---
title: "Claude Codeに、切れないSSHとCodexを持たせたかった"
date: 2026-12-30T21:00:00+09:00
draft: true
description: "つないだまま使えるSSHと、Claude Codeの下で働く別のAIが欲しかった。端末を1つ持たせて、両方できるようにした。aiterm-mcpを作った理由と、今の使い方を書く。"
tags: ["Claude Code", "Codex", "SSH", "MCP", "OSS"]
cover:
  image: "cover.png"
---

[aiterm-mcp](https://github.com/kitepon/aiterm-mcp) を作り始めた時、欲しいものが2つあった。

1つは、つないだまま使えるSSH。もう1つは、Claude Codeの下で働いてくれる別のAIだ。

そこで、Claude Codeに端末を1つ持たせた。これで両方できるようになった。

## SSHを、つないだままにしたかった

俺は、自宅のサーバーの世話をClaude Codeに任せている。

Claude Codeは、コマンドを1つ打つたびにSSHでつなぎ直していた。10個打てば、10回ログインする。さっき移動したフォルダも、次のコマンドでは元に戻っている。

短い間に何度もログインするので、サーバーはそれを攻撃だと判断した。俺は、自分のサーバーに入れなくなった。

aiterm-mcpは、端末を1つ開いたままにする。SSHでつなぐのは最初の1回で済む。その後は、人がターミナルを開いて作業する時と同じように使える。

![前は、コマンドを1つ打つたびにつなぎ直していた。今は、1回つないだら、そのまま使える。](ssh.png)

## Codexに、Claude Codeを手伝ってほしかった

開いたままの端末では、会話しながら使う道具も動く。Codexもその1つだ。Claude Codeが自分の端末でCodexを起動して、仕事を頼める。

6月に、[rpgdev](https://github.com/kitepon/rpgdev)というものを作っていた。AIの作業を、RPGの戦闘画面にして見せるアプリだ。プログラムはClaude Codeに書かせて、絵や曲はCodexに作らせたかった。

2つのAIを横に並べると、俺が間に立って「それはCodexの担当」「そこはClaudeに戻して」と振り分けることになる。

それで、CodexをClaude Codeの下に置いた。Claude Codeが「この敵の絵を描け」と頼み、できた絵を受け取ってゲームに組み込む。俺は「rpgdev作って」と言って、あとは眺めていればよくなった。

![Claude Codeに頼まれて、Codexが描いた敵。](boss.png)

今は、Grok、Cursor、Antigravityにも同じように頼める。

## 終わったら、答えが届くようにした

Codexは仕事を終えると、自分の画面に答えを出す。頼んだClaude Codeは、終わったことに気づかない。人が「終わったよ」と教えるか、Claude Codeが何度も画面を見に行く必要があった。

そこで、終わったら答えがClaude Codeに届くようにした。待つ間、Claude Codeは別の仕事を進められる。休んでいても、答えが届けば続きを始める。

![前は、だれかがCodexの画面を見張っていた。今は、終わると答えが届く。](reply.png)

途中で止まった時も知らせが来る。9月に、仕事を頼まれたAIが混雑のエラーで止まり、頼んだAIがそれを知らずに70分待っていたことがあった。今は、エラーや利用上限で止まれば、止まったと届く。

## 試してみる

Node.js 18以上と、ログインを済ませたClaude CodeとCodexを用意して、この2行を打つ。

```bash
npm install -g aiterm-mcp@latest
aiterm-setup --json
```

結果に `"status": "ready"` と出たら、Claude Codeを再起動する。

SSHを使うなら、こう頼む。

> aitermで端末を開いて、自宅のサーバーにSSHでつないで。つないだまま、ディスクの空きと、動いているコンテナを見て。

Codexに任せるなら、こう頼む。

> aitermでCodexを起動して、このフォルダのREADMEを3行にまとめてもらって。答えが届いたら見せて。

答えが自動で届くのは、端末で動かすClaude Codeの2.1.259以上だ。Claude Desktopのチャットと、Web版では届かない。

aiterm-mcpは無料で使える。くわしいことは、[Aitermのページ](https://kitepon.dev/products/aiterm/)に書いてある。

{{< linkcard url="https://github.com/kitepon/aiterm-mcp" title="aiterm-mcp" desc="Claude Codeなどに端末を持たせて、SSHも、Codexやほかのエージェントも、その中で動かすMCPサーバー。MITライセンス。" site="GitHub" >}}
