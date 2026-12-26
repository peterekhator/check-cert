# Working on check-cert

One bash script that tells people whether Chrome's March 15, 2027 change affects their website. To **use** the tool, read [SKILL.md](SKILL.md). This file is for **changing** it.

## Files

| File | What it is |
|---|---|
| `check-cert.sh` | The whole tool |
| `SKILL.md` | Instructions for agents that run it |
| `tests/test.sh` | Tests, using throwaway certificates on this computer |
| `README.md` | The page people read first |

## Test

```bash
shellcheck check-cert.sh tests/test.sh
bash tests/test.sh
```

The tests need no internet, but they do use ports 18443 to 18447. GitHub runs them on Linux and macOS for every pull request.

## Rules

- **Keep it to one file that needs only bash and openssl.** People read it before they run it, so keep it short and plain.
- **It must run on the bash 3.2 and LibreSSL that ship with macOS.** No associative arrays, `mapfile` or `${var,,}`.
- **It only reads.** Don't add anything that changes a certificate, server or DNS record, or sends data anywhere except to the site being checked.
- **When it can't tell, it says so** and exits with `2`. Never report an unknown site as fine.
- **Keep the output words and exit codes stable.** Scripts and `SKILL.md` depend on them. If you change them, update `README.md`, `SKILL.md` and the tests together.
- **Don't overstate the risk.** Encryption isn't broken, and a site's own P-256 key is fine for now. Every claim about Chrome's plan needs a link to the original source.
- Every bug fix comes with a test that fails without it.
- Use conventional commit messages, such as `fix: ...` and `feat: ...`, and open a pull request.
