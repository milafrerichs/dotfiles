---
name: leaving-pr-comments
description: Use whenever you post a comment, review, or reply on GitHub on the user's behalf, including replies to CodeRabbit and other bots.
---

# Leaving PR Comments

Start every comment you post for the user with this note, so readers know an
agent wrote it:

```md
> [!NOTE]
> 🤖 **<model> responding on behalf of <user>**

The comment starts here.
```

`<model>` is the readable name of the model that wrote the comment, as the
harness reports it. Never guess or swap in another name; if none is reported,
use the harness name. `<user>` is the user's GitHub login.

Use it for top-level comments, inline comments, replies to people and bots,
and the reason you give before resolving a thread. Leave it out of:

- PR descriptions and commit messages
- text the user asked you to post word for word
- bare bot commands such as `@coderabbitai review`

Add no second signature, heading, or horizontal rule.

## Writing the comment

- Lead with the conclusion.
- Point to the code, check, or reproduction that supports it.
- Keep it short. No thanks, filler, or status narration.
- Say what you verified and what is your judgment.
- Leave out secrets, customer data, and local paths.
- Write names in backticks (`@name`) unless you mean to notify that person.

After posting, check that GitHub returned the comment URL. Resolve a thread
only after its reply is posted.
