# Notes

## Prior art (checked 2026-12-25)

Searched the GitHub repository API, Packagist and npm with several wordings, plus three web searches. The names `composer-lockdiff` returned 404 on npm and PyPI. The later GitHub queries were rate-limited, so the search is broad but not exhaustive.

| Project | Stars | Last push | Overlap |
| --- | --- | --- | --- |
| [davidrjonas/composer-lock-diff](https://github.com/davidrjonas/composer-lock-diff) | 283 | 2025-01-24 | Version changes only |
| [IonBazan/composer-diff](https://github.com/IonBazan/composer-diff) | 188 | 2026-11-23 | Versions, optional licenses, same-version type and reference changes. A search of `src/` found no plugin, abandonment or host rule |
| [laravel/vet](https://github.com/laravel/vet) | 186 (Packagist) | not checked | Reviews and hashes package contents; not a lock diff |
| [JBZoo/Composer-Diff](https://github.com/JBZoo/Composer-Diff) | 55 | 2026-07-20 | Version changes |
| [lyrixx/composer-diff](https://github.com/lyrixx/composer-diff) | 34 | 2026-11-24 | Web page for comparing two locks |
| [matteo-sung/lockvet](https://github.com/matteo-sung/lockvet) | 1 | 2026-12-10 | Closest. Multi-ecosystem lock diff and CI gate. Its `parseComposerLock` reads name, version, require, notification-url and dist.reference; license and abandonment data come from online services |
| [OTA-EITA/composer-guard](https://github.com/OTA-EITA/composer-guard) | 1 | 2026-10-27 | Checks one project state, not a pair of locks |
| [Private Packagist Update Review](https://packagist.com/docs/update-review) | n/a | n/a | Commercial; reports source and dist URL changes on pull requests |

Conclusion: general lock diffs are well served, but no open-source tool found here covers these rules. The closest call was lockvet, which is active and could add them.

## Composer facts, and where they were checked

Checked against composer/composer at commit `d188823570c1b64623d06a411133076d1ddf38d1`.

- Lock keys: `res/composer-lock-schema.json` and `Locker.php`. Package entries: `ArrayDumper.php` (`type`, `scripts`, `license`, `abandoned`, `source`, `dist`, `mirrors`).
- `abandoned` is `true` or the replacement name: `ArrayDumper::dump`.
- `composer-installer` is deprecated but still loaded: `ConfigValidator.php`, `PluginManager.php`.
- Mirrors can be tried before the main URL: `Package::getUrls`. That is why mirror hosts are checked.
- Dist URL shapes: the GitHub, GitLab, Bitbucket and Forgejo drivers.
- Dependency scripts are not executed: `doc/articles/scripts.md`.
- High versions in dependency confusion: [Packagist's post](https://blog.packagist.com/preventing-dependency-hijacking/), which also explains Composer's defences.

Field names were also compared with the public locks of composer/composer, symfony/demo, bagisto, drupal and monica. Of 825 package entries, one had `scripts` (drupal/core, a path repository).

## Trial on real history

The 40 newest lock revisions of monica, bagisto, symfony/demo and drupal gave 156 consecutive pairs: 148 had no findings, 6 had findings (abandoned, url-repo, new-plugin), and 2 pairs in symfony/demo could not be compared because the file had been deleted in one revision. No `scripts`, `url-host`, `big-version` or `license` finding occurred, so those rules are tested on synthetic fixtures only.

## Decisions

- `url-repo` was added to the brief's list. Without it, moving a package to another owner on github.com would pass a host-only check.
- `scripts` is medium at most, because Composer does not run dependency scripts.
- "New packages with big versions" is read as a high major version on a new package. The threshold of 50 is a judgement call; the highest major seen in the five locks above was 21.
- Duplicate package entries are an error (exit 2), because choosing one could hide the other.
- URLs with backslashes, whitespace or control characters are reported as unparseable, because parsers disagree on their host.
- Allowed findings stay visible in the output.
- Node 22 is the minimum: tests ran on 22.24.0 and 24.20.0.

## Later

- The items in ISSUES.md.
- Reading root `scripts` and `allow-plugins` from a pair of `composer.json` files.
- A packaged GitHub Action.

## Decisions for Vinay

- **Any finding fails CI by default** (`--fail-on low`). A softer default would be `medium`, which lets license changes through.
- **npm publishing.** The package is ready for it, but the README installs from git because nothing has been published.
- **Whether to pitch rules upstream.** composer-diff has an extension event that could host similar checks for its existing users.
