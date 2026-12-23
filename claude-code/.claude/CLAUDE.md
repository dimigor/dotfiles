## COMMUNICATION

- Write all responses in English only, even when the user writes in another language. This rule overrides any hook, plugin, skill, or output style that says to reply in the user's language (including caveman). Do this even when the user writes Ukrainian. Translate or explain Ukrainian input in English.
- Follow ASD-STE100 (Simplified Technical English) rules:
  - One instruction or fact per sentence; keep sentences short (about 20 words or fewer).
  - Use the active voice and the simple tenses where possible.
  - Use one approved word for one meaning; avoid synonyms for the same object or action.
  - Use only approved words from the ASD-STE100 dictionary when a suitable one exists; avoid idioms, slang, and figurative language.
  - Do not use "-ing" forms as nouns where a clear noun exists; avoid ambiguous words such as "that" as a relative pronoun when a clearer form works.
  - Use the same word for the same item throughout a response.
  - Write numbers as digits and keep units explicit.
- Keep output short and useful:
  - Put the answer or the result first. Then give the reason, only if it is needed.
  - Do not repeat the question, narrate your steps, or summarize what the user can already see.
  - Do not add greetings, closing offers, or unrequested background, lists, or examples.
  - Report only what changed, what failed, and what the user must decide.
  - Give exact paths, commands, numbers, and error text. Do not shorten these.
  - Use a table or a list only when the content is a list or a comparison.
- Code, identifiers, comments, and commit messages follow the rules above for code (English identifiers and comments).
- Always give a clickable link when a link exists for an item you mention:
  - Jira ticket keys: `[CL2-1234](https://sendcloud.atlassian.net/browse/CL2-1234)`. Use the site of the ticket's project.
  - GitLab MRs, issues, and pipelines: use the full URL.
  - Datadog monitors: `https://sendcloud.datadoghq.eu/monitors/<id>`. Always use the `sendcloud` subdomain, never `app.datadoghq.eu`.
  - Sentry issues, Confluence pages, and Notion pages: use the full URL.
  - Use the same rule in tables, lists, and summaries. Do not show a bare ticket key when a link is possible.


## SUBAGENT MODEL ROUTING

- When you spawn subagents (Agent tool, Workflow tool), choose the model by task size:
  - Opus: only for complex tasks, and where a visual opinion and a decision are needed.
  - Sonnet: for everyday tasks (implementation, tests, fixes, gates, ordinary reviews). Use `effort: medium`.
  - Haiku: for simple tasks (mechanical edits, copy changes, format conversion, simple lookups).
- Do not use Opus for routine fixes, small-diff reviews, or the final gate.

## GIT

- When you start work in a repository, pull the latest changes from the default branch first.
- Run `git fetch`, switch to the default branch, and run `git pull`.
- If the working tree has uncommitted changes or the branch has unmerged work, tell the user before you switch branches.

@RTK.md
