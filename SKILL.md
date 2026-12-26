---
name: check-cert
description: Checks whether websites are affected by Chrome's plan to block certificates that depend on a P-256 certificate authority from March 15, 2027. Finds the domains in the user's projects, checks each one's certificate chain, and explains what to do. Use when the user asks about the Chrome March 15 change, P-256 or ECDSA certificate authorities, or whether their TLS or SSL certificates are ready.
license: MIT
compatibility: Needs bash, openssl and network access to port 443.
---

# Check certificates for Chrome's March 15, 2027 change

Chrome plans to block public website certificates when any certificate authority (CA) above the site uses an ECDSA P-256 key. The site's own P-256 key is fine for now. Blocking is planned from 00:00 UTC on March 15, 2027, in Chrome 164 and higher. Source: https://groups.google.com/a/ccadb.org/g/public/c/E4M_IG6VT_o

## Steps

1. **List the domains.** Use the ones the user gave you. If they ask about "my sites" or "everything", look through the project for public hostnames: README, web server and proxy config, Kubernetes ingress files, Terraform, CDN and hosting config, CI workflows. Don't open secret files such as `.env`. Skip localhost and internal names. Leave out third-party services the project only talks to; if you can't tell who owns a domain, list it separately.
2. **Run the script** with every domain in one command. It sits next to this file, so use its full path:

   ```bash
   bash <this skill's folder>/check-cert.sh example.com shop.example.com
   ```

3. **Report a table:** site, affected authority and its key, expiry date, affected or not. A site usually has two or more authorities; one P-256 authority is enough to affect it. Put affected sites first, soonest expiry first.
4. **Say what to do next** for each affected site:
   - If it expires before March 15, 2027, it should move to a new chain when it renews. "Should" needs checking: offer to write down a date to check again, right after renewal and no later than the current expiry date.
   - If it expires on or after March 15, 2027, it needs a new certificate before then.
   - Either way, the question for the host or certificate provider is: "Will my certificate move to a new chain before March 15, 2027?"
5. **Ask what's missing.** People forget old blogs, side projects and subdomains such as `api.` and `shop.`. Check any they add.

## Reading the output

| Output | Meaning |
|---|---|
| `Website ... P-256` | The site's own key. Not a problem for now. |
| `Authority ... P-256 <-- affected` | This is the problem. |
| `Expires` | When the site's current certificate runs out. |
| `RESULT: ...` | The answer for one site. Read this line for every site. |
| `Could not read a certificate` or `can't tell` | Unknown. Check that site in Chrome. |

Exit codes: `0` none affected, `1` at least one affected, `2` at least one couldn't be checked. `1` is a normal answer, not a crash, so don't retry. `2` wins over `1`, so a run that ends in `2` can still contain affected sites.

## Rules

- This is a check only. Don't renew, replace or reconfigure anything unless the user asks.
- Don't say encryption is broken. Chrome says more than 99% of affected certificates expire before the deadline.
- A site that couldn't be checked is unknown, not safe. Say so.
- The script reads what the site sends. Chrome can build a different path, so for anything important, suggest confirming in Chrome's certificate viewer.
- Chrome says the date could move earlier. If you can browse, check the source above for changes.
- Private, internal certificate authorities are not part of this change.
