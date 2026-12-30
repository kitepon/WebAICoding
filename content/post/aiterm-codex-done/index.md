---
title: "AIに頼んだ仕事を、見張らなくていい"
date: 2026-12-30T21:00:00+09:00
draft: true
description: "Claude CodeがCodexに仕事を頼んでも、終わったことには気づけない。だから、だれかが見張ることになる。aiterm-mcpを入れると、終わった時に答えが返ってくる。"
tags: ["Claude Code", "Codex", "MCP", "OSS"]
cover:
  image: "cover.png"
---

人に仕事を頼んだら、終わった時に「終わりました」と言ってくる。だから頼んだ方は、待つ間に別のことができる。

AI同士だと、これができない。

Claude Codeが、Codexに仕事を頼んだとする。Codexは仕事を終えると、自分の画面に答えを出す。それだけだ。頼んだClaude Codeは、終わったことに気づかない。

だから、だれかが見張ることになる。人が画面をのぞいて、Claude Codeに「終わったよ」と教える。そうでなければ、Claude Codeが何度も画面を見に行く。せっかく仕事を任せたのに、手が空かない。

俺は、AIに頼んだ仕事を見張りたくない。だから [aiterm-mcp](https://github.com/kitepon/aiterm-mcp) に、返事を届ける機能を付けた。

## 終わったら、返事が来る

aiterm-mcpを入れると、Codexが仕事を終えた時に、その答えがClaude Codeに届く。

![前は、だれかがCodexの画面を見張っていた。今は、終わると答えが届く。](reply.png)

待つ間、Claude Codeは別の仕事を進められる。やることがなくて休んでいても、答えが届けば続きを始める。

だから、Claude Codeには最後まで頼んでしまえる。

> Codexに、古いテストの書き直しを頼んで。終わったら結果を確かめて、直す所があれば、もう一度頼んで。

途中で人が「終わったよ」と教える必要はない。

## 止まった時も、返事が来る

見張りをやめるには、もう1つ要るものがあった。

9月に、仕事を頼まれたAIが、混雑のエラーで止まった。頼んだAIはそれを知らずに、70分待っていた。

終わった時しか返事が来ないなら、結局は心配で見に行くことになる。だから今は、エラーや利用上限で止まった時にも、止まったという返事が来る。決めた時間を過ぎても終わらない時も、そう知らせてくる。

## 試してみる

Node.js 18以上と、ログインを済ませたClaude CodeとCodexを用意して、この2行を打つ。

```bash
npm install -g aiterm-mcp@latest
aiterm-setup --json
```

結果に `"status": "ready"` と出たら、Claude Codeを再起動して、こう頼む。

> aitermでCodexを起動して、このフォルダのREADMEを3行にまとめてもらって。答えが届いたら見せて。

頼んだら、あとは放っておいていい。

答えが自動で届くのは、端末で動かすClaude Codeだ。バージョンは2.1.259以上が要る。Claude Desktopのチャットと、Web版では届かない。

aiterm-mcpは無料で使える。くわしいことは、[Aitermのページ](https://kitepon.dev/products/aiterm/)に書いてある。

{{< linkcard url="https://github.com/kitepon/aiterm-mcp" title="aiterm-mcp" desc="Claude Codeなどに端末を持たせて、その中でCodexやほかのAIを動かすMCPサーバー。MITライセンス。" site="GitHub" >}}
