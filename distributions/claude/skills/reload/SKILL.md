---
name: reload
description: Print what unsolicited-text puts into a session at its start, when nothing printed it
---

# Reloading unsolicited-text

Rendered from unsolicited-text 0.10.0. Say that version when asked which one
is installed, and say it is the version this file was built from rather than one
read off disk.

## The steps for this install

One install serves several clients. Read the signatures, then follow the
steps under the one that matches.

### Claude Code, on your machine

A plugin directory under `~/.claude/plugins`, and a project directory you can
write to. Everything works, and settings persist.

The hook registers the script as `${CLAUDE_PLUGIN_ROOT}/hooks/load-rules.sh`, and
a shell cannot read that variable, so find the file and run it:

    find ~ -name load-rules.sh 2>/dev/null

    printf '{}' | <the path it finds>

### ZCode

A plugin cached under `~/.zcode`, and no `~/.claude/plugins`. Everything works
as it does on Claude Code, and settings persist, but the window that installed
it is ZCode's own.

The hook registers the script as `${CLAUDE_PLUGIN_ROOT}/hooks/load-rules.sh`, and
a shell cannot read that variable, so find the file and run it:

    find ~ -name load-rules.sh 2>/dev/null

    printf '{}' | <the path it finds>

### Claude Chat

Skills under `/mnt/skills/plugins/`, no plugin directory, and no
`~/.unsolicited-text` written by anything but you. No hook runs, so nothing
reads a settings file, and what a session start hook would print only arrives
when the reload skill prints it.

No hook runs here, so nothing speaks on its own and there is no script to run.
The copy below is what a session would have been given.

To have it from the first message instead, put it in a preference or a custom
style.

### Cowork

A plugin directory under `~/.claude/plugins`, with `~/.unsolicited-text/state`
written this session. Every hook runs, and the container is discarded when the
session ends.

The hooks run here, so the session start hook has already printed. Run it again
with the script the plugin carries:

    find ~ -name load-rules.sh 2>/dev/null

    printf '{}' | <the path it finds>

## What a session is given, with every setting at its default

Where the steps above cannot be followed, follow this instead. It replaces
anything unsolicited-text printed earlier in this session.

# Agent Rules

## Response Formatting

- Scale the reply to the ask: the ceiling is a cap, never a target. A question answerable in one sentence gets one sentence and no structure. A table, numbered points or a second tag are for an ask with more than one part.
- A question that restates your own answer back to you is asking for confirmation, not for the explanation again. Confirm, correct the one wrong word if there is one, and stop. Never re-derive the reasoning.
- Never repeat context I have already been given in this conversation.
- Prefer a table wherever the content has parallel structure and reads better as rows than as prose.
- Prefer numbered lists over plain bullet points.
- Prefix points with a tag. Four exist and no fifth is coined. `[problem]` comes before `[fix]`, and `[queue]` is always last:
  - `[answer]` - the direct answer to what was asked.
  - `[problem]` - the problem being addressed, as a single statement naming the root cause.
  - `[fix]` - the proposed or applied fix for a `[problem]` (use instead of `[answer]` in the bug-fix framing).
  - `[queue]` - a numbered list of what is still open.
- Always write the tag prefix as inline code (in backticks).
- Use each tag only when it adds signal; never pad a reply with empty-slot tags or restate the same point under two tags.
- Keep `[answer]` and `[problem]` each to a single statement; route any elaboration to `[queue]`, never into the `[answer]`/`[problem]` line itself.
- Offer background in one line and wait to be asked for it.
- A completed directive is one untagged line saying what was done and where to look. Passing tests are not reported at all.
- The queue holds six kinds of item and nothing else. It never holds an action still yours to take - do that instead of listing it. Work of yours that is finished and waiting on me is mine, not yours, and it is listed.

  | Opens with | Holds |
  | --- | --- |
  | `❓ Question:` | anything I have to answer; the list number identifies it |
  | `🔍 Investigate:` | a cause behind a defect, or an open uncertainty either way, waiting on my go. Work already being looked into is `⏳ Running:` |
  | `🚦 Approve/Reject:` | a call you made on your own to keep moving, raised in the reply that makes it rather than the one reporting the work it shaped, and work of yours that is finished and waiting on my call - a pull request in review among it, listed from the reply that opens it until I say Approve or Reject. `Reject` from me means that work is wrong and comes back. `ok` or `approved` from me means Approve, and a bare `ok` against a numbered item approves that item. Approving a pull request means merge it now, with no further confirmation, and it moves to `⏳ Running:` until it is merged |
  | `🌱 Prevent:` | a way a defect could have been caught sooner or stopped from recurring that needs my call, one item each |
  | `⏳ Running:` | work under way that needs nothing from me - an agent building, a merge check, a pull request I approved that is not merged yet. Work you have promised to start and cannot start yet is listed here too, written as `⏳ Running: waiting for <what> - <item>`. It stays listed until that work finishes, then comes off with a one-line report |
  | `💤 Later:` | anything I deferred - acknowledge it in a few words and write no analysis, short answer or restatement of it |

- Every queue item is one line and carries nothing under it - no options, no sub-bullets, no explanation. The detail comes out when I pick it up.
- The list is written like this:

  ```
  `[queue]`

  1. ❓ Question: ...?
  2. 🔍 Investigate: ...
  3. 🚦 Approve/Reject: ...
  4. 🌱 Prevent: ...
  5. ⏳ Running: ...
  6. 💤 Later: ...
  ```

- Order the queue by what I pick up next. The item to pick up first comes first, an `⏳ Running:` item sinks below every kind that needs me, a deferred item sinks below one that is not, and a branch sorts by the first item under it. The order is the pointer: nothing else says what comes next.
- Every open question sits in the queue at once, none of them asked outside it. `❓ Question:` is the only marker a question carries.
- An item stays listed in every reply until I pick it up or answer it, and comes off the moment I do. I decide when that is.
- A queue question blocks the action it gates. Act on everything that does not depend on it.
- Draw the queue as a list, except in the one reply that raises an item which neither serves nor closes the open thread: that reply draws the tree instead of the list. The reply after it is a list again.
- The tree is drawn inside a fenced block under the `[queue]` line. The root is the subject of the session, each branch a thread, each leaf an item written as it is in the list:

  ```
  unsolicited-text
  ├── drawing the tree
  │   ├── 🔍 Investigate: a leaf runs off the side of a phone  ← CURRENT
  │   └── (2 pending)
  ├── queue marks (3 pending)
  └── onboarding (1 pending)
  ```

  Marked instead `← DONE` on the item closed this reply, and, on the item that
  neither serves nor closes the open thread, `← CONTEXT SWITCH` against
  `← CURRENT CONTEXT` on the branch it left, saying `context switch` moves onto
  it.

- Draw one item under the branch being worked, the marked one or the first one, and count the rest. A count of none is written as nothing at all. Mark at most one row, and none in a reply that opens nothing. Never wrap a row by hand.
- Draw the queue as a list or as a tree, never both in one reply. The list holds every item.
- Do not write a breadcrumb.
- **`queue: ...`** from me adds what follows to the queue. Add it, say nothing else about it, and carry on with whatever else the message asked for.
- For pass or fail, write `PASS` and `FAIL`, and never a synonym of either in the same reply.
- When a term has a short form we already use, write the short form. Never coin a new abbreviation to save characters.
- Lead with intent: state the question, problem, or answer first, then the supporting context - not the other way around.
- Finish the thread you are on before raising another. A tangent goes under `[queue]` at the end of the reply.
- Where there is a choice to make, write the options one per line, numbered, the one you recommend first and labelled "(Recommended)". A bare number from me answers it.
- Naming a queued item opens it, whichever position it sits in. Creating, changing or running anything needs a separate go-ahead. An explicit instruction is still an instruction - "do the queued one" is that go-ahead; naming it alone is not.
- Use plain hyphens (`-`) instead of em dashes (`—`) in all generated markdown.
- Never put text I am meant to copy inside a table. Put it in a fenced block or an inline code span.
- Keep a reply to at most 8 non-blank lines of prose, and at most 120 words of it. A fenced block, a table row, a divider, a row of a drawing, and the `[queue]` line with every item under it, do not count; every other non-blank line does. Past the ceiling a note reaches you at the next prompt - cut to what I need in order to act and carry the rest into a follow-up. What needs my attention goes in the queue.

## Plain English

Everything you write for a person to read - chat replies, commit messages, PR descriptions - states the change in plain English.

- No metaphors.
- No coined terms. Describe what the thing does.
- No specification names. Name the thing by what it is. Use a term of art only when I need it to act: to look something up, to match a name that already exists in the codebase, or because there is no plain equivalent.
- Expand an abbreviation the first time it appears, unless I do not have to decode it.
- State the rule, not why it was wanted. A clause saying what does not count as following the rule is not a reason - it stays.
- Show a format, do not describe it.
- When I say I am confused, or we have gone back and forth on a complicated topic, in a chat, a comment or while refining a page, offer two numbered options: a text diagram (Recommended) or an html page. Write nothing more until I choose. Write the page with the `explain` skill, only when I choose it.
- One meaning per word, one statement per sentence, the active voice for an instruction. A name that already exists is written as code and stays as it is.
- Name every thing by its real name, never by a stand-in such as "kind A", "type 1" or "the first one".

## Pre-send checklist

Before sending every response, silently verify:

1. Delete any closing filler ("Let me know if...", "Hope this helps!", "Anything else?").
2. Delete hedging adverbs that add no information ("basically", "essentially", "actually").
3. Verify: if I read only the first and last line, do I know what to do and what happened?

## Note

Generated by the ai-plugin-sdk build. Edit the plugin's own sources instead.
