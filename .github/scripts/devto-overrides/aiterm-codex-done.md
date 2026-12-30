When I started [aiterm-mcp](https://github.com/kitepon/aiterm-mcp), I wanted two things.

One was SSH that stays connected. The other was a different AI working under Claude Code.

So I gave Claude Code one terminal of its own. That made both possible.

## I wanted SSH to stay connected

I let Claude Code look after my home server.

Claude Code used to reconnect over SSH for every single command. Ten commands meant ten logins. If it moved to a folder, the next command was back where it started.

To the server, that many logins looked like an attack, and it locked me out of my own machine.

aiterm-mcp keeps one terminal open. Claude Code connects over SSH once. After that, it works the way you do when you open a terminal yourself.

![Before, every command opened a new connection. Now it connects once and stays connected.](https://kitepon.dev/blog/post/aiterm-codex-done/ssh-en.png)

## I wanted Codex to help Claude Code

A terminal that stays open can also run tools you talk to. Codex is one of them. Claude Code can start Codex in its own terminal and give it work.

In June I was building [rpgdev](https://github.com/kitepon/rpgdev), an app that shows an AI's work as an RPG battle. I wanted Claude Code to write the program, and Codex to make the art and the music.

Put two AIs side by side, and I end up between them, sorting the work. "That one is for Codex." "Give that back to Claude."

So I put Codex under Claude Code. Claude Code asks it to draw an enemy, takes the picture and builds it into the game. I said "make rpgdev", and could just watch.

![An enemy Codex drew because Claude Code asked for it.](https://kitepon.dev/blog/post/aiterm-codex-done/boss.png)

Today Claude Code can hand work to Grok, Cursor and Antigravity the same way.

## I made the answer come back

When Codex finishes, it prints the answer on its own screen. Claude Code, which asked for it, doesn't notice. Either a person had to say "it's done", or Claude Code had to go back and read that screen again and again.

So I made the answer go to Claude Code when the job is done. While it waits, Claude Code can work on something else. If it's resting, the answer wakes it and it carries on.

![Before, somebody watched Codex's screen. Now the answer arrives when the job is done.](https://kitepon.dev/blog/post/aiterm-codex-done/reply-en.png)

You also hear about it when the work stops halfway. In September, an AI that had been given a job stopped on an "overloaded" error, and the AI that had asked for it waited 70 minutes without knowing. Now, if the work stops on an error or a usage limit, you're told it stopped.

## Try it

You need Node.js 18 or later, and Claude Code and Codex, both signed in. Then run these two lines.

```bash
npm install -g aiterm-mcp@latest
aiterm-setup --json
```

When the result says `"status": "ready"`, restart Claude Code.

For SSH, ask it this:

> Open a terminal with aiterm and connect to my home server over SSH. Stay connected, and check the free disk space and the running containers.

To give Codex a job, ask it this:

> Use aiterm to start Codex and have it sum up this folder's README in three lines. Show me the answer when it arrives.

Automatic replies work with Claude Code running in a terminal, version 2.1.259 or later. They don't reach Claude Desktop chats or the web version.

aiterm-mcp is free to use. There is more on [the Aiterm page](https://kitepon.dev/en/products/aiterm/?utm_source=devto&utm_medium=article&utm_campaign=20261230-aiterm-article).
