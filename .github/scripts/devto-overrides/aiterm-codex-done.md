When you ask a person to do something, they tell you when it's done. So while you wait, you can get on with something else.

AIs don't do that for each other.

Say Claude Code asks Codex to do a job. When Codex finishes, it prints the answer on its own screen. That's all. Claude Code, which asked for it, never notices.

So somebody has to keep watch. You look at the screen and tell Claude Code "it's done". Or Claude Code goes and reads that screen again and again. The work was handed over, and still nobody is free.

I don't want to keep watch over work I gave to an AI. So I made [aiterm-mcp](https://github.com/kitepon/aiterm-mcp) deliver the reply.

## When it's done, you get a reply

With aiterm-mcp installed, Codex's answer goes to Claude Code when the job is finished.

![Before, somebody watched Codex's screen. Now the answer arrives when the job is done.](https://kitepon.dev/blog/post/aiterm-codex-done/reply-en.png)

While it waits, Claude Code can work on something else. If it has nothing to do and is resting, the answer wakes it and it carries on.

So you can ask Claude Code for the whole thing at once.

> Ask Codex to rewrite the old tests. When it's done, check the result, and if something needs fixing, ask again.

Nobody has to step in halfway to say "it's done".

## When it stops, you get a reply too

To stop keeping watch, one more thing was needed.

In September, an AI that had been given a job stopped on an "overloaded" error. The AI that had asked for it didn't know, and waited 70 minutes.

If a reply only comes when things go well, you end up checking anyway. So now you also get a reply when the work stops on an error or a usage limit. If it isn't finished within the time you set, you're told that too.

## Try it

You need Node.js 18 or later, and Claude Code and Codex, both signed in. Then run these two lines.

```bash
npm install -g aiterm-mcp@latest
aiterm-setup --json
```

When the result says `"status": "ready"`, restart Claude Code and ask it:

> Use aiterm to start Codex and have it sum up this folder's README in three lines. Show me the answer when it arrives.

Then leave it alone.

Automatic replies work with Claude Code running in a terminal, version 2.1.259 or later. They don't reach Claude Desktop chats or the web version.

aiterm-mcp is free to use. There is more on [the Aiterm page](https://kitepon.dev/en/products/aiterm/?utm_source=devto&utm_medium=article&utm_campaign=20261230-aiterm-article).
