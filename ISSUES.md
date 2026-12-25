# Day-one issues

`publish.sh` creates one GitHub issue per `##` heading. Each is a complete, small contribution.

## Flag a moved tag: same version, different commit

If a package keeps its version but `source.reference` or `dist.reference` changes, the tag was moved upstream or the lock was edited. Nothing reports that today.

**Do:** add a `ref-moved` rule (medium) in `src/index.js`. Skip branch versions (`dev-*` and `*-dev`), where new commits are normal.

**Done when:** there is a `fixtures/ref-moved` pair, a test that `dev-main` is not flagged, and a README table row. The "Same URL, new commit" gotcha is updated.

## Flag https to http downgrades

A URL that goes from `https://` to `http://` on the same host is not reported, because only the host is compared.

**Do:** add a `url-scheme` rule (high) for `dist` and `source` when an existing package goes from https to http.

**Done when:** a fixture pair and a README table row exist, and tests show that http to https and https to ssh are not flagged.

## Flag new packages whose dist and source point at different repositories

A new package can list a trusted `source` and a `dist` archive from another owner on the same host. There is no older entry to compare it with, so `url-repo` stays quiet.

**Do:** for new packages, compare `repoOf(dist)` with `repoOf(source)` when both are known, and report a mismatch as `dist-source-mismatch` (medium).

**Done when:** a fixture pair and README row exist, and tests cover a match, a mismatch, and an unknown dist shape (no finding).

## Flag existing packages that jump to a very high version

`big-version` only looks at new packages. An internal package going from 1.4.0 to 99.0.0 is the classic dependency-confusion pattern and is missed.

**Do:** in `checkBigVersion`, also report an existing package whose old major is below the threshold and whose new major is at or above it.

**Done when:** tests cover 1.4.0 to 99.0.0 (flagged), 98.0.0 to 99.0.0 (not flagged) and `dev-main` to 99.0.0 (pick a behaviour and explain it). The README table and gotcha are updated.

## Report new autoload "files" entries

Files listed under `autoload.files` are loaded on every request, unlike classes, so a new entry deserves a look.

**Do:** add an `autoload-files` rule (low) that reports paths added to `autoload.files` of an existing package.

**Done when:** a fixture pair and README row exist, and tests cover added, removed and reordered paths; only added paths are reported.

## Report packages that move from packages-dev to packages

A development tool that becomes a production dependency ships to servers. The tool matches packages across both lists but does not mention the move.

**Do:** add a `dev-to-prod` rule (low) in `compareLocks`, using the `dev` flag that `parseLock` already stores.

**Done when:** a fixture pair and README row exist, and a test shows that the opposite move is not reported.

## Add Markdown output for pull request comments

Text output is made for logs. A table would be easier to read in a pull request comment.

**Do:** add `--markdown`, printing one table with severity, rule, package, version and message. Pass every value through `clean()` and escape `|`, backticks, `<` and `@`, because lock contents are untrusted.

**Done when:** tests cover a normal report, an empty report and a package name containing `|`; using it with `--json` exits 2; `--help` and the README mention it.
