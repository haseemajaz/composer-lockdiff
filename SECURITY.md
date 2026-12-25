# Security

Please report vulnerabilities privately through [GitHub's private reporting form](https://github.com/vinay-tr/composer-lockdiff/security/advisories/new), not in a public issue. Only the latest release is supported.

In scope:

- a crafted `composer.lock` that hides a change the README says is flagged
- a crafted lock that causes exit code 0 when it should not
- lock contents that inject terminal escapes or CI commands through the output
- code execution, file writes or network access caused by reading a lock

The gaps listed under "Gotchas" in the README are known limits. Improvements to them are welcome as normal issues.

The tool reads two files, writes to stdout and stderr, and makes no network calls.
