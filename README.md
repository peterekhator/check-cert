<p align="center">
  <img src="assets/banner.jpg" alt="Is your website on Chrome's list? A website ID card with a gold SIGNED seal, standing in front of a city at dusk." width="100%">
</p>

# check-cert

**Will Chrome block your website on March 15, 2027? Find out in one command.**

[![test](https://github.com/peterekhator/check-cert/actions/workflows/test.yml/badge.svg)](https://github.com/peterekhator/check-cert/actions/workflows/test.yml)
[![license: MIT](https://img.shields.io/badge/license-MIT-D9C58A)](LICENSE)

From March 15, 2027, [Chrome plans to block](https://groups.google.com/a/ccadb.org/g/public/c/E4M_IG6VT_o) public website certificates that depend on a certificate authority with an older kind of key, called ECDSA P-256. About one in four active website certificates do today.

This small script tells you if yours is one of them.

## Use it

You need `bash` and `openssl`. Macs and most Linux computers already have both.

```bash
curl -fsSLO https://raw.githubusercontent.com/peterekhator/check-cert/main/check-cert.sh
bash check-cert.sh example.com
```

Check as many sites as you like:

```bash
bash check-cert.sh example.com shop.example.com blog.example.com
```

It only reads the certificates a site already shows to every visitor. It changes nothing and sends nothing anywhere else.

## Use it with your AI agent

This repo is also an [agent skill](https://agentskills.io). Your agent looks through your project, lists the domains it finds, checks them all, and tells you which ones need attention.

```bash
npx skills add peterekhator/check-cert
```

That works with Claude Code, Codex, Cursor and many others. For Claude Code, you can also clone it straight into your skills folder:

```bash
git clone https://github.com/peterekhator/check-cert ~/.claude/skills/check-cert
```

Then ask:

> Find every domain in this project and check it for Chrome's March 15 certificate change.

The skill only checks. It tells your agent not to renew or change anything unless you ask. You can read [exactly what it says](SKILL.md) first.

## What you'll see

<p align="center">
  <img src="assets/demo.png" alt="Terminal output for three sites. peterekhator.com and github.com each have a P-256 authority marked as affected. youtube.com has none." width="100%">
</p>

<sub>Real results from December 26, 2026. Sites renew their certificates often, so yours may show something different today.</sub>

## How to read it

Think of a certificate as an ID card for your website. A company your browser trusts, called a certificate authority, has to sign it.

| Line | What it means |
|---|---|
| **Website** | Your own certificate. P-256 here is **fine for now**. |
| **Expires** | When it runs out. It should be renewed before then. |
| **Authority** | A company above you in the chain. **P-256 here is the problem.** |
| **RESULT** | The short answer. |

## My site is affected. Now what?

**Don't panic.** Encryption isn't broken, and Chrome says more than 99% of these certificates expire before the deadline anyway. Most should come back with a stronger authority when they renew.

"Should" is worth checking, so:

1. **Check every site you own**, including the ones you forgot about.
2. **Ask your host or certificate provider:** "Will my certificate move to a new chain before March 15, 2027?"
3. **Check again after it renews.** Don't wait for the last week. Chrome says the date could move earlier.

## Use it in a script

| Exit code | Meaning |
|---|---|
| `0` | No P-256 authority found |
| `1` | At least one site is affected |
| `2` | At least one site couldn't be checked. Others may still be affected, so read each `RESULT` line. |

## What it can't tell you

- It checks the certificates your site **sends**. Chrome sometimes builds a different path to a trusted root, so treat Chrome's own certificate viewer as the final word.
- Some sites send only their own certificate. The script says so when it can't tell.
- Chrome's plan covers **public** websites. Private, internal certificate authorities are not part of it.

## Sources

- [Chrome's notice to certificate authorities](https://groups.google.com/a/ccadb.org/g/public/c/E4M_IG6VT_o), December 3, 2026
- [US government joint statement](https://www.whitehouse.gov/wp-content/uploads/2026/12/Encryption-Statement.pdf), December 2, 2026

## Who made this

I'm [Peter Ekhator](https://peterekhator.com). I write about [running AI in production](https://peterekhator.com/writing/), and I'm on [X](https://x.com/peteroekhator) and [YouTube](https://www.youtube.com/@peteroekhator).

Found a mistake, or a site it gets wrong? [Open an issue](https://github.com/peterekhator/check-cert/issues).

[MIT license](LICENSE)
