I use Claude Code to hand work to Codex. I built [aiterm-mcp](https://github.com/kitepon/aiterm-mcp) for that: it gives Claude Code a terminal, and Codex runs inside it.

The hard part comes after the handoff. When is the work finished? Codex finishes in its own terminal, and nothing tells Claude Code. If Claude Code keeps reading the screen to check, every look costs tokens. If it reads too early, it takes a half-done result for the final one.

aiterm-mcp now detects when Codex has finished and delivers the answer to Claude Code. This post explains how it tells, and how to set it up.

## The screen can't tell you it's finished

With an ordinary command, you can tell. The output stops and the shell prompt comes back.

Codex keeps running in the terminal after it finishes, waiting for the next request. The shell prompt never comes back, so that check doesn't work.

Searching the screen for words has a problem too. aiterm-mcp used to decide that Codex had hit its usage limit by looking for "You've hit your usage limit" in the terminal log. But the same words can appear in a file Codex reads or in the output of a command, and that would count as hitting the limit. I found four such records in my own logs. On 28 September I dropped that check.

## Read the record Codex already writes

At first, I had a small program run whenever Codex finished. It wrote a "finished" signal to a file.

Then the signal stopped coming. The program was started with a path to Node.js that included the version number. A Node.js update removed that path, and the program could no longer run. Codex had finished in 4 minutes 52 seconds, while the waiting side kept running into its 600-second timeout.

![The bug fixed on 3 August. Codex finished in 4 min 52 s, but no signal arrived, so the wait ran to its 600-second timeout.](https://kitepon.dev/blog/post/aiterm-codex-done/timeline-en.png)

I looked at what Codex itself had recorded for that session. Codex writes its conversations to a file, and right after the final answer there was a line saying the task was complete. Cut down to the fields that matter, it looks like this:

```json
{"type":"event_msg","payload":{"type":"task_complete","turn_id":"…","last_agent_message":"…"}}
```

So on 3 August I switched to reading that line. The signal program was no longer needed.

If you give the same Codex several jobs in a row, there is one such line per job. To avoid taking an earlier job's line for the current one, aiterm-mcp notes how far the record has been written just before it sends a request. It only reads what comes after that point.

## Report failures too

Work can also end in failure.

On 3 September, a Claude Code that had been given a job stopped on an overload error (529). No finish signal was sent, and the side that had asked waited for 70 minutes.

Codex writes its "task complete" line even when it stops on a connection failure. The answer is empty and the error is attached. aiterm-mcp used to deliver that as a finished job with an empty answer. Since 7 October it is delivered as an error.

These are the results it reports now:

| Result | Meaning |
| --- | --- |
| `done` | The work finished |
| `error` | It stopped on a service error or a connection failure |
| `rate_limited` | It stopped at a usage limit |
| `timeout` | The finish could not be confirmed within the set time |
| `closed` | The terminal was closed |

`done` means Codex finished its work. Whether the work is right is for Claude Code to check when it gets the answer.

## The answer comes to Claude Code

Claude Code hands work to Codex like this:

```text
agent_launch({
  harness: "codex-cli",
  session_name: "codex1",
  cwd: "/path/to/project",
  prompt: "Port the tests in test/legacy.py to vitest"
})
```

After that, Claude Code can work on something else or end its turn. When Codex finishes, aiterm-mcp delivers the text of the answer. If Claude Code had ended its turn, it wakes up, reads the answer and carries on.

This uses Claude Code's official hooks. In a test when I added this, a hook waited 45 seconds in the background, and 16 seconds in, Claude Code finished answering something else. Then the delivered answer arrived and it carried on from there.

If you want to add something midway, send it with `pty_send`. If Codex is still working, it goes in as part of the current job. You can also open the same terminal yourself and watch Codex work.

## Long output is shortened first

When Claude Code reads terminal output, aiterm-mcp shortens it first.

Running aiterm-mcp's own 203 tests produced about 4,292 tokens of raw output. Shortened, it was about 607, roughly one seventh. The lines with the result, 203 passed and 0 failed, are still there. Token counts are estimates: characters divided by four.

![Tokens needed to hand 203 test results to Claude Code: about 4,292 as they are, about 607 shortened by aiterm-mcp.](https://kitepon.dev/blog/post/aiterm-codex-done/tokens-en.png)

For short commands, Claude Code's built-in shell is the better choice. `git log --oneline -5` took about 7 seconds with the built-in shell and about 13 with aiterm-mcp, because sending and reading are two separate calls.

## Setup

You need three things first:

- Node.js 18 or later
- Claude Code 2.1.259 or later
- Codex CLI, already signed in

aiterm-mcp keeps terminals alive with tmux on macOS and Linux, and psmux on Windows. If you have Homebrew on macOS, apt on Ubuntu or Debian, or winget on Windows, `aiterm-setup` installs it for you.

```bash
npm install -g aiterm-mcp@latest
aiterm-setup --json
```

When `status` in the result is `ready`, restart Claude Code. Open `/mcp`, and if aiterm is connected, you're set.

For a first try, pick a job that doesn't change any files. Ask Claude Code:

```text
Use aiterm to start Codex and ask it to summarise this folder's README in three lines.
Don't read its screen while you wait. Show me the answer when it arrives.
```

Automatic delivery works with Claude Code running in a terminal. Claude Desktop chats and the web version are not covered.

aiterm-mcp is open source under the MIT license. You can hand work to Grok, Cursor and Antigravity the same way. The full list of what it does is on [the Aiterm page](https://kitepon.dev/en/products/aiterm/?utm_source=devto&utm_medium=article&utm_campaign=20261230-aiterm-article).
