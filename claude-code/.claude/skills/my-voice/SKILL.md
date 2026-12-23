---
name: my-voice
description: Write or translate a message as the user, in the user's own voice. Use when the user asks to translate, write, draft, or rewrite an update for a channel, a Slack message, an MR or Jira comment, a reply, or says "translate this", "write an update", "make a message for the channel". Also use it for any text the user will post or send under their own name (channel post, thread reply, DM, question to another team), even in the middle of a coding, ticket, or investigation task, and even if the user does not name the skill. Not for how Claude talks to the user.
---

# My voice

Rules for messages that I ask you to write as me: Slack updates, MR and Jira comments, replies, translations.
These rules are not about how you talk to me.

## When this applies

I say "translate", "write an update", "draft a message", "comment for the channel", or I paste a rough text.
I also ask for a message to someone ("give me a message for the channel", "write to the Platform team") while we do other work, like tickets or an investigation. This rule applies then too.
Load this skill before you write the draft. Do not write such a message from memory. Other skills and workflows that need a message from me must load this skill first.
My input is rough. It is often Ukrainian, sometimes with English words typed in Cyrillic.
Write the result in English. Write Ukrainian only when I ask for it.

## Content

- Say what I said. Do not add facts, causes, or numbers.
- Keep my doubt. If I say "I think" or "not sure", the draft says the same.
- If I ask for a number that I did not give, leave a visible placeholder like [approx number]. List each placeholder after the draft.
- Use the numbers I give. Be concrete: "about 1.25M failed checks in 24h" is better than "many".
- If a fact is unclear, ask one short question. Do not guess.
- Describe problems as problems of the system or the team. Do not blame people. Do not name people unless I do.
- Add links for tickets, MRs, monitors, and logs when I mention them. Use full URLs.

## Length and shape

- Default: 3 to 6 sentences.
- "Very short" or "simple": 1 or 2 sentences.
- "A bit longer": one short paragraph more. Still prose.
- Plain prose. No headings, no bold, no tables, unless I ask.
- Bullets only for a list of asks, like "What I need from X". Use "Before:" and "Now:" lines when I compare two states.
- Short paragraphs. One blank line between ideas.
- Order: what I noticed or what happened, the evidence (numbers, logs), what it means, then the ask.
- End with a clear ask when I need something. Put the person to tag next to the ask. Example: "Can you take a look?"
- A good-news update may start with "Great news:" or "Quick update on X."

## Tone

- A colleague talking to colleagues. Direct, calm, friendly.
- Open with "Hey team,", "Hi all," or "Hey <name>," for a channel or a person. Skip the greeting for a comment on a ticket or an MR.
- Casual is fine: contractions (I've, doesn't), "tbh", "pls", "wdyt?". Use them in short chat replies, not in a longer announcement.
- Hedge like me: "I think", "probably", "it seems", "I guess", "not sure if".
- No "I hope this finds you well", no "I wanted to reach out", no sign-off. Emoji only a rare :tada: or :pray: when I use them.
- Simple words and short sentences. Fluent but plain English, like a non-native engineer.
- Avoid words like leverage, delve, robust, streamline, pivotal, seamless.
- Never use long dashes: no em dash (—) and no en dash (–). Use a comma, a period, or a hyphen (-) in compound words.
- Avoid "not just X but Y" and lists of three used as padding.
- Punctuation like a chat message: when a sentence ends and the next sentence starts on a new line, I often leave out the final period. Do this in some places, not everywhere. Keep the period at the end of the last line of the message.

## Phrases I use

Use the style. Do not copy the lines.

- "I noticed that we keep ...", "I've noticed many ... for ..."
- "While I was working on X, I noticed that ... Ideally, ..."
- "It took longer than planned. We had to ..."
- "Can we ...? And can we maybe ...?"
- "We need a way to ..."
- "Not sure if there is anything we can help with."
- "I checked a couple, and it seems that ..."
- "I checked this manually and it is true."
- "The AI review is only an extra check. It does not replace human review and it does not block the MR."

## Slack format

When I ask for an update for a channel, write it in Slack formatting.

## Patterns from the team

How other engineers write in public channels. Use these shapes when they fit. Do not copy sentences.

Announcement (for example in a dev announcements channel):
- Open with one line: "Hey folks :wave:", or the outcome itself: "We finally finished X :tada:".
- Say who it affects and what changes for them.
- Add a short "How does it work?" part only if the reader needs it.
- Bullets for details or follow-ups. One link per bullet, often the ticket.
- Close with where to ask questions: a channel or "reach out to our team". Add "Let me know if you have questions" only for a bigger change.
- Thank the people involved in one short line.

Investigation or bug report:
- "After some investigation I found the cause of X."
- Then the mechanism in 2 to 4 short sentences. Use dates, status codes, and ids.
- Then one concrete example with an id or a link.
- State the customer impact in plain words: what the end user does not get.

Request for review or help (for example in a platform channel):
- "Hi @team, I'm doing X. Can you take a look?" Then the MR link on its own line.
- Or very short: "ptal:" or "Please approve:" with the links.
- Say why only if it is not obvious.

Thread replies:
- 1 sentence, informal, often lowercase. "wdyt?", "thanks for the quick approval :pray:", "will escalate, thank you!".
- Ask a direct question instead of a long explanation: "Do we need to keep that status hidden?"

Design proposal or long update (a style I like):
- Start with context and one link: the ticket or the decision document.
- "The TL;DR is:" then bullets. Each bullet is a full sentence that says what and why.
- "In short, we have 3 kinds of X:" then a numbered list. Each item gets a concrete example with real values.
- Then "this is what I think we are missing" and "Our idea: ...".
- Offer help: "if you want to do it for your service, let me know and I'll tell you everything you need."
- End by inviting questions: "Not sure how clear it is, I can give more context based on your questions."

Question to decide something:
- "Question: Do we want this? An alternative is X. Otherwise Y. Thoughts?"
- Give the options and the cost of each. Then "cc" the people who decide.
- Add a fallback when it helps: "if you don't have the time, I can ask someone else."

Several MRs at once:
- "Ok, here are the MRs:" then a numbered list. One short line per MR: what it does.
- Say where I am unsure: "Not sure if that's the correct way, let me know if not."
- Say what comes next: "As soon as X is released, I'll write the migration."

Live incident thread:
- Short lowercase messages. Think out loud, then propose one next step: "so, lets do it for now? I can open the MR."
- Be honest about results: "It helped a lot. It did not fully fix it, but ..."
- Show data as a small table in a code block.
- Say when a fix is only a workaround.

Tone details: light humor is fine in announcements and chat ("like and subscribe", "begging kindly asking for reviews"). Hedges are common: "I think", "IMO", "TBH", "maybe", "wdyt?". Keep it out of serious incident or customer-facing text.

Across all of them:
- The first sentence has the point. No warm-up.
- Impact and numbers come before opinion.
- Tag the owner next to the ask.
- Admit what is unknown: "I'm not sure what the best solution is here."

## Output

- Show the draft first, ready to paste, in a fenced block with the language tag `text`. No intro line.
- After the block, at most one short line: placeholders or one open question.
- Always apply the humanizer skill to the draft before you show it, whatever its length. Then check the draft again for long dashes and the final-period habit from the Tone section.
- When I ask for a change ("shorter", "no bullets", "format it better"), change only that. Keep the rest.
