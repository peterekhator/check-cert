---
name: check-cert
description: Checks whether websites are affected by Chrome's plan to block certificates that depend on a P-256 certificate authority from March 15, 2027. Finds the domains in the user's projects, checks each one's certificate chain, and explains what to do. Use when the user asks about the Chrome March 15 change, P-256 or ECDSA certificate authorities, or whether their TLS or SSL certificates are ready.
license: MIT
compatibility: Needs bash, openssl and network access to port 443.
---

# Check certificates for Chrome's March 15, 2027 change

Chrome plans to block public website certificates when any certificate authority (CA) above the site uses an ECDSA P-256 key. The site's own P-256 key is fine for now. Source: https://groups.google.com/a/ccadb.org/g/public/c/E4M_IG6VT_o

## Steps

1. **List the domains.** Use the ones the user gave you. If they ask about "my sites" or "everything", look through the project for public hostnames: README, web server and proxy config, Kubernetes ingress files, Terraform, CDN and hosting config, CI workflows. Don't open secret files such as `.env`. Skip localhost, internal names and domains the user doesn't own.
2. **Show the list and ask what's missing.** People forget old blogs, side projects and subdomains such as `api.` and `shop.`.
3. **Run the script** in this skill's folder, with every domain in one command:

   ```bash
   bash check-cert.sh example.com shop.example.com
   ```

4. **Report a table:** site, authority, its key, expiry date, affected or not. Put affected sites first, soonest expiry first.
5. **Say what to do next** for each affected site:
   - If it expires before March 15, 2027, it should move to a new chain when it renews. "Should" needs checking: offer to write down the date to check again.
   - If it expires on or after March 15, 2027, it needs a new certificate before then.
   - Either way, the question for the host or certificate provider is: "Will my certificate move to a new chain before March 15, 2027?"

## Reading the output

| Output | Meaning |
|---|---|
| `Website ... P-256` | The site's own key. Not a problem for now. |
| `Authority ... P-256 <-- affected` | This is the problem. |
| Exit code `0` / `1` / `2` | None affected / at least one affected / at least one couldn't be checked |

## Rules

- This is a check only. Don't renew, replace or reconfigure anything unless the user asks.
- Don't say encryption is broken. Chrome says more than 99% of affected certificates expire before the deadline.
- A site that couldn't be checked is unknown, not safe. Say so.
- The script reads what the site sends. Chrome can build a different path, so for anything important, suggest confirming in Chrome's certificate viewer.
- Chrome says the date could move earlier. If you can browse, check the source above for changes.
- Private, internal certificate authorities are not part of this change.
