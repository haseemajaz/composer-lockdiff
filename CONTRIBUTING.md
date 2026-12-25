# Contributing

Setup is a clone and Node.js 22 or newer. Run `npm test`; CI runs the same command.

## What gets merged quickly

- A fix for a false positive or a missed change, with a test that fails without it.
- A new dist URL shape in `src/urls.js`, with a link to where the shape is documented or generated.
- A new rule that reads fields already in `composer.lock`, comes with a fixture pair, and explains what a reviewer should do about it.
- Clearer messages or docs.
- Any issue labelled `good first issue`, one per pull request.

## What gets closed

- Runtime dependencies.
- Network calls. The tool must give the same answer offline.
- Vulnerability lookups; `composer audit` does that.
- General version-diff tables; composer-diff does that well.
- Support for other package managers.
- Claims about Composer's behaviour without a link to its docs or source.
- Reformatting or refactoring without a behaviour reason.

## Adding a rule

1. Add a `check...` function in `src/index.js` and its name to `RULES`.
2. Add `fixtures/<rule>/old.lock` and `new.lock`, using invented `acme/*` packages and `example.net` hosts.
3. Add the expected findings to `EXPECTED` in `test/cli.test.js`, and edge cases to `test/rules.test.js`.
4. Add a row to the README table.
