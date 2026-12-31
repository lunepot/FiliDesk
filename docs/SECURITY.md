# Security Policy

## Reporting a vulnerability

Please do not open a public issue for security vulnerabilities.

Report them privately through GitHub's
[private vulnerability reporting](https://github.com/lunepot/FiliDesk/security/advisories/new)
for this repository. Include:

- a description of the issue and its impact,
- steps to reproduce it (platform, FiliDesk version, configuration),
- any proof-of-concept code or logs you can share.

We will acknowledge the report, investigate, and coordinate a fix and
disclosure timeline with you. There is currently no bug bounty programme.

## Scope

Reports about the FiliDesk client in this repository are in scope. Issues in
the public rendezvous/relay infrastructure or in upstream components may be
forwarded to the respective maintainers.

## Handling secrets (contributors and maintainers)

API keys, signing keys, passwords, and tokens are credentials. Treat any
exposed secret as compromised.

- Never send a secret value to an AI assistant, chat, issue, pull request,
  screenshot, or log. Refer to secrets by variable name only.
- In code, reference only the variable name (for example `SECRET_KEY` read
  from the environment). Never hard-code a value, and never add a fallback
  default secret.
- Locally, keep values in a `.env` file copied from `.env.example`. `.env`
  and key/certificate files are git-ignored; check `git status` before every
  commit. Real values must never reach GitHub.
- In CI and production, enter values manually as private/sensitive
  environment variables or GitHub Actions secrets in the platform UI
  (`secrets.<NAME>` in workflows). Do not print them in workflow logs.
- Use different keys for development and production, with the smallest
  permissions that work.
- Set a spending/billing limit with every paid provider whose key you use, so
  a leaked key cannot run up an unbounded bill.
- If a secret is exposed anywhere (commit, chat, screenshot, log), rotate or
  revoke it at the provider immediately; deleting the commit is not enough.
- Maintainers: enable GitHub secret scanning and push protection for this
  repository (Settings → Code security), and review Dependabot/secret-scanning
  alerts promptly.
