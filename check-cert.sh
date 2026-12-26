#!/usr/bin/env bash
# Is your website on Chrome's March 15, 2027 list?
#
# Chrome plans to block public website certificates when any certificate
# authority (CA) above the site uses an ECDSA P-256 key. This script shows
# which key each authority uses.
#
#   bash check-cert.sh example.com
#   bash check-cert.sh example.com shop.example.com example.org:8443
#
# Exit codes: 0 = nothing affected, 1 = at least one site affected,
#             2 = at least one site could not be checked (others may be affected)
# Needs only bash and openssl. It reads certificates and changes nothing.
# https://github.com/peterekhator/check-cert

usage() {
  echo "Usage: bash check-cert.sh example.com [more-sites.com ...]"
}

red='' gold='' green='' off=''
if [ -t 1 ] && [ -z "${NO_COLOR:-}" ]; then
  red=$'\033[1;31m' gold=$'\033[1;33m' green=$'\033[1;32m' off=$'\033[0m'
fi

key_of() {
  local text curve bits
  text=$(openssl x509 -noout -text 2>/dev/null <<<"$1")
  curve=$(grep -m1 -oE 'prime256v1|secp384r1|secp521r1' <<<"$text")
  case "$curve" in
    prime256v1) echo "P-256" ;;
    secp384r1) echo "P-384" ;;
    secp521r1) echo "P-521" ;;
    *)
      if grep -q 'Public Key Algorithm: rsaEncryption' <<<"$text"; then
        bits=$(grep -m1 -oE '[0-9]+ bit' <<<"$text")
        echo "RSA $bits"
      else
        grep -m1 'Public Key Algorithm' <<<"$text" | sed 's/.*: *//'
      fi
      ;;
  esac
}

name_of() {
  openssl x509 -noout -subject 2>/dev/null <<<"$1" | sed 's/.*CN *= *//'
}

# Returns 0 = not affected, 1 = affected, 2 = could not tell
check() {
  local site host port chain line cert='' own='' inside=0 n=0 hit=0 key
  site=${1#https://}
  site=${site#http://}
  site=${site%%/*}
  host=${site%%:*}
  port=443
  [ "$host" != "$site" ] && port=${site##*:}

  if ! [[ $host =~ ^[A-Za-z0-9]([A-Za-z0-9.-]*[A-Za-z0-9])?$ && $port =~ ^[0-9]+$ ]]; then
    echo "\"$1\" doesn't look like a website address"
    return 2
  fi

  chain=$(openssl s_client -connect "$host:$port" -servername "$host" -showcerts </dev/null 2>/dev/null)

  while IFS= read -r line; do
    case "$line" in *"BEGIN CERTIFICATE"*) inside=1 cert='' ;; esac
    [ "$inside" = 1 ] && cert+="$line"$'\n'
    case "$line" in
      *"END CERTIFICATE"*)
        inside=0
        # Some servers send their own certificate twice. The copy isn't an authority.
        [ "$cert" = "$own" ] && continue
        key=$(key_of "$cert")
        if [ "$n" = 0 ]; then
          own=$cert
          echo "Website    $(name_of "$cert")    $key"
          echo "Expires    $(openssl x509 -noout -enddate <<<"$cert" | cut -d= -f2)"
        elif [ "$key" = "P-256" ]; then
          hit=1
          echo "${red}Authority  $(name_of "$cert")    $key    <-- affected${off}"
        else
          echo "Authority  $(name_of "$cert")    $key"
        fi
        n=$((n + 1))
        ;;
    esac
  done <<<"$chain"

  if [ "$n" = 0 ]; then
    echo "Could not read a certificate from $site"
    return 2
  elif [ "$n" = 1 ]; then
    echo "RESULT: $site sent only its own certificate, so this can't tell. Check it in Chrome."
    return 2
  elif [ "$hit" = 1 ]; then
    echo "${gold}RESULT: $site needs a new certificate chain before March 15, 2027${off}"
    return 1
  fi
  echo "${green}RESULT: no P-256 authority found for $site${off}"
}

case "${1:-}" in
  '') usage >&2; exit 2 ;;
  -h | --help) usage; exit 0 ;;
esac
command -v openssl >/dev/null 2>&1 || { echo "This script needs openssl." >&2; exit 2; }

affected=0 unknown=0 first=1
for site in "$@"; do
  [ "$first" = 1 ] || echo
  first=0
  check "$site"
  case $? in 1) affected=1 ;; 2) unknown=1 ;; esac
done
[ "$unknown" = 1 ] && exit 2
exit "$affected"
