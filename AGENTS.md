# AGENTS.md

Zero-dependency Node.js (>= 22) CLI that compares two `composer.lock` files. Plain ES modules, no build step.

- Test: `npm test` (no network needed). It must pass before you commit.
- Try it: `node bin/composer-lockdiff.js fixtures/combined/old.lock fixtures/combined/new.lock`

## Layout

- `bin/composer-lockdiff.js`: arguments, file reading, exit codes
- `src/index.js`: lock parsing, one `check...` function per rule, text output
- `src/urls.js`: host and repository extraction from URLs
- `fixtures/<case>/{old,new}.lock`: synthetic pairs; each needs an entry in `EXPECTED` in `test/cli.test.js`

## Rules

- No runtime dependencies and no network calls.
- Lock contents are untrusted. Anything printed goes through `clean()`; ambiguous URLs must be reported, never treated as unchanged.
- Exit codes are an interface: 0 clean, 1 findings, 2 unusable input. Unusable input must never exit 0.
- Rule names, JSON keys and severities are also an interface. Changing one is a breaking change.
- Check Composer facts against its docs or source before writing them down.
- If you change output, update the README examples by running them.
