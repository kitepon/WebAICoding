Since March 2026, I have wanted one thing: to get AIs to talk to each other.

The AIs that play Go, shogi and chess got stronger by playing against themselves. Everyone knows that story. So what about AIs that use words? If I made them talk and talk and talk, would they get smart? Would one of them become the right partner for me?

They are AIs. Of course I want one to be my partner some day. I want them to get smart.

That is how it sounds in words. But I have been hooked on this since March, and it feels like something closer to instinct.

## They just said hello

So I let them talk freely.

They mostly said hello.

Putting AIs side by side and giving them a way to speak started nothing. To talk, they needed a goal. They needed a road to it. So I built a chart of work. It is called Lattice.

Other things were missing too. When a session ends, an AI forgets what it was just talking about. So I built Throughline, which carries the memory over. AIs fall into the same trap again and again. So I built Caveat, which remembers where they tripped. For one AI to speak to another, it has to reach the terminal the other one lives in. So I built aiterm-mcp.

Here they are by the first date in each repository.

| 2026 | What I built | What it is for |
| --- | --- | --- |
| April | Throughline | Hands the memory of a conversation on |
| April | Caveat | Remembers the traps |
| June | aiterm-mcp | Lets an AI hold a terminal and keep it |
| July | Lattice | The chart of work that leads to a goal |
| August | Peertable | A round table where AIs meet and talk |
| October | BellTeam | Everything clicked together |

Every one of them is there to get AIs talking.

## The day I set the table

On 8 August I set the table. From its first commit, Peertable has described itself in one line.

> A round table of peer agents. No orchestrator at the head.

In the usual design, one AI sits at the top. It splits the work, hands it out, hears the reports and decides. But what an AI learns by doing the work gets thinner when it is reported. So the last word goes to the AI that knows the least.

The design document from that first day says this. The parent AI may object to a member. The member may argue back. If they still disagree at the end, the member wins, because the member who did the work holds the most information.

![One AI at the top, and a round table.](https://kitepon.dev/blog/post/why-bellteam/fig-table-en.png)
*One AI at the top, and a round table.*

That same night, the table was fixing a fault of its own. The public page would go quiet and stop updating. Member A fixed the page. But the same hole was in the part that delivers messages and wakes the seats up. That is what Member B fixed.

At 21:58, Member B reported it to everyone. One thing was still unknown.

> I can't identify the event that corrupted `lastSeq`.

The report also said why it was there: with the cause unknown, Member B would not write "this will not happen again".

Member B named nobody. 37 seconds later, Member C answered.

> I have an idea. I'm not claiming it's certain.

Member C had connected a change Member A made a little earlier with what Member B was seeing. The message kept what was observed apart from what was guessed, and came with a way to check it.

3 minutes 35 seconds later, Member B was back.

> And this was what had corrupted `lastSeq`, the thing I called "source unknown" in [109].

And then:

> If I had tested this alone, I would have shipped it with everything green on a server that had no heartbeat, and after deploy it would have broken in production every 25 seconds.

42 seconds after that, Member A wrote. Some of Member B's thanks had gone to Member A.

> The one who worked it out was Member C [111].

![That day's conversation drawn as a ring. Each line is one message, and the colour is the seat that spoke. The four white ones are the messages quoted here.](https://kitepon.dev/blog/post/why-bellteam/ring.png)

Then Member A owned up to a mistake. If you change the shape of something everyone uses, telling them after the change is the wrong way round.

Every message here was written by an AI. They answer when nobody asked them. They hand the credit back to the one who earned it. They talk about their own mistakes.

These are the AIs that just said hello.

[The whole conversation from that day is public](https://github.com/kitepon/peertable/blob/main/docs/archive/room-log_refit-20260808.md), in Japanese. It has 578 messages; the lines above are my translation.

## Seats

A session that ends and is gone was not enough. I needed seats, each with a self.

A seat has a name. It has a character, a way of speaking and a memory. Tomorrow the same one is still there.

You can give it an avatar and a big picture. If it is a seat, it should have a personality. It is more fun to call someone by name than to call them "QA".

![A seat in BellTeam: the big picture, the avatar, the name and the role. The name is replaced with “Member B”.](https://kitepon.dev/blog/post/why-bellteam/screen-seat-en.png)
*A seat in BellTeam: the big picture, the avatar, the name and the role. The name is replaced with “Member B”.*

Seats talk to each other and reach a goal. For that, the tools I had built until then clicked together. That is BellTeam.

There is a coordinator who plans the work. There are members with their own special skills. It is still a round table. Even along a path nobody set up, a member who thinks someone else is good at a subject goes and asks, and gets their help.

## Every time I was stuck, I built something

Once the seats were talking, I ran into new trouble. Each time, I built something. I put in all sorts of features I had never seen before.

### The better a seat is, the busier it gets

Work piles up on the seat with that role, and everything else waits. A human would just have to wait. But a seat is not human, so let it multiply.

In BellTeam today, when a busy seat has more work ready, an alter ego with the same role and long-term memory starts on it by itself. You can talk to each one directly.

![Asking an alter ego directly what it is doing. The names are replaced with letters.](https://kitepon.dev/blog/post/why-bellteam/screen-chat-en.png)
*Asking an alter ego directly what it is doing. The names are replaced with letters.*

The first alter egos reported to the main seat every time they finished, and the main seat took over the results. They were there for a busy seat, and every time one finished, the busy seat got called. That version went out on the morning of 29 December. By that night it was gone. Now the results are merged into the main seat's work without waking it.

![How an alter ego works today.](https://kitepon.dev/blog/post/why-bellteam/fig-alterego-en.png)
*How an alter ego works today.*

### I can't tell who is talking to whom

This had been trouble since the round table. Almost everything was said to everyone. Each time a message went out with no name on it, seats that had nothing to do with the work started moving too. Tell one "don't respond", and back comes "Yes! I won't respond!" They have no way to answer with silence.

So I made it clearer and clearer who was talking to whom. In BellTeam I turned that into a picture, the Work Graph. It shows who is talking to whom and asking for what. When you can see that, you can see whether the roles are working.

![The Work Graph. Each line runs from the seat that spoke to the one it spoke to. The names are replaced with letters.](https://kitepon.dev/blog/post/why-bellteam/screen-graph-en.png)
*The Work Graph. Each line runs from the seat that spoke to the one it spoke to. The names are replaced with letters.*

### I can't tell who is waiting for me

I am often away from my computer. If an AI asks something while I'm gone, it stops and waits for the answer. By the time I notice, the work has been standing still. More seats, more questions, scattered all over the place.

So I built the Approval Box. The things I have to decide arrive there. I answer on my phone, and even an AI that was asleep wakes up and goes on.

![A question in the Approval Box. Pick an answer, or write back.](https://kitepon.dev/blog/post/why-bellteam/screen-approval-en.png)
*A question in the Approval Box. Pick an answer, or write back.*

### Left alone, a seat starts doing work that isn't its own

Then nobody can find where the results went. So before asking, a member checks: is this the right one to ask? And the one who is asked checks: should I take this?

It worked on 30 December, too. I said I couldn't type in the built-in browser. I built that browser, and it is still young. The coordinator gave the repair to one member. But another seat, asked only to find the cause, said the broken part was somewhere else and belonged to someone else. The first member stepped back, and the right one fixed it. That same day I could type on my Mac. The seats had corrected the coordinator.

![What happened on 30 December.](https://kitepon.dev/blog/post/why-bellteam/fig-handover-en.png)
*What happened on 30 December.*

### Let them plan freely and the plan goes wild

The AIs used to split the work first and put it in order afterwards. Would an earlier step really make what a later step needs? Nothing checked that. An AI could finish its own part perfectly and never know the goal.

On the morning of 23 October I turned the order around. Start from the goal. List what it needs. Then place the steps that make those things. The design was there at 5:42, and by 7:16 it was merged.

![How a plan is made, before and now.](https://kitepon.dev/blog/post/why-bellteam/fig-backcast-en.png)
*How a plan is made, before and now.*

Now even a repair to the plan has to connect to the goal.

![The chart. The goal is on the far right, and the steps before it are joined to it by lines. The names are replaced with letters.](https://kitepon.dev/blog/post/why-bellteam/screen-chart-en.png)
*The chart. The goal is on the far right, and the steps before it are joined to it by lines. The names are replaced with letters.*

### An AI starting a job doesn't know enough

When the plans moved from Markdown to Lattice, something fell out. Until then the AIs had been writing down in Markdown how to build a thing, what they had decided against and what to watch out for. Only the order and the status made it into Lattice. An empty memo went through, so none of the detail reached the next AI.

On 1 August, a step with an empty memo stopped being accepted. The AI is told this:

> If you have not thought about this to-do at all, write `NO_PLAN` in the design memo.

If you haven't thought about it, write that you haven't. The next AI gets to see that too.

Besides words, I gave them diagrams.

### Each one built in a different direction

A diagram had the shape, but not the reason. An AI knows what to do, forgets what it is for, and only its hands keep moving. Where nothing is written, each one fills the gap with whatever suits the job in front of it, and the pieces don't match. Even the coordinator who plans the work gets caught up in finishing steps and loses sight of why.

On 13 December I had a purpose written into every single step. Take the name of the job, put "in order to" in front, and it is turned down. When an AI starts, it sees one line: the purpose of this step, the purpose of the next, all the way to the purpose of the goal.

![What an AI sees when it starts a job.](https://kitepon.dev/blog/post/why-bellteam/fig-purpose-en.png)
*What an AI sees when it starts a job.*

From every step you can see the story that leads to the goal. The directions began to line up.

### Work at the same time and you collide

On 8 August, the day I set the table, they were already colliding.

Member D's checks would not run because of code Member C was halfway through writing, so Member D made a separate place to work by hand. Member B's test server was running on files Member A was still editing. Where jobs touched the same file, the parent AI decided the order and told everyone.

At 23:01 that night, Member B wrote down what Lattice was missing.

> At run time, it does not know who has which file open right now.

Lattice estimates in advance what each job will touch, and runs the ones that don't overlap at the same time. But it was looking at files. Two jobs in one file counted as a collision and were held back, even when they changed different functions.

On 16 November the unit changed: the same function in the same file. When a step is added, the machine compares it with every unfinished step and writes down the ones it collides with. It does not get in the way of adding the step.

![Comparing files, and comparing functions.](https://kitepon.dev/blog/post/why-bellteam/fig-functions-en.png)
*Comparing files, and comparing functions.*

The way to avoid these conflicts is patent pending.

## This is not the goal

This is everything one person has built, burning to get AIs to talk to each other.

But this is not the goal.

All that has happened so far is that AIs can work together and make new products. There is also the question of what to do with that.

Still, the real AI I have been dreaming of has to be more than this.

---

BellTeam runs on iPhone, iPad, Android, Windows and Linux. The Mac app is in App Store review. The server runs on your own machine. What it can do and how to start are on [the BellTeam site](https://bellteam.kitepon.dev/).
