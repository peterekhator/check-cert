#!/usr/bin/env bash
# Makes throwaway certificates, serves them on this computer and checks the answers.
# No internet needed.
set -u
cd "$(dirname "$0")/.." || exit 1
work=$(mktemp -d)
pids=() failed=0
trap 'kill "${pids[@]}" 2>/dev/null; rm -rf "$work"' EXIT

key() { # name, kind
  case "$2" in
    rsa) openssl genrsa -out "$work/$1.key" 2048 2>/dev/null ;;
    *) openssl ecparam -name "$2" -genkey -noout -out "$work/$1.key" ;;
  esac
}

# site <name> <authority key> <port>: a P-256 site signed by an authority with the given key
site() {
  key "$1-ca" "$2"
  key "$1" prime256v1
  openssl req -x509 -new -key "$work/$1-ca.key" -subj "/CN=Test authority $1" -days 2 -out "$work/$1-ca.crt" 2>/dev/null
  openssl req -new -key "$work/$1.key" -subj "/CN=localhost" -out "$work/$1.csr" 2>/dev/null
  openssl x509 -req -in "$work/$1.csr" -CA "$work/$1-ca.crt" -CAkey "$work/$1-ca.key" -set_serial 1 -days 2 -out "$work/$1.crt" 2>/dev/null
  serve "$1" "$3" -cert_chain "$work/$1-ca.crt"
}

serve() { # name, port, extra options
  local name=$1 port=$2
  shift 2
  openssl s_server -accept "$port" -cert "$work/$name.crt" -key "$work/$name.key" "$@" -www </dev/null >/dev/null 2>&1 &
  pids+=($!)
}

expect() { # description, exit code, text, arguments...
  local what=$1 code=$2 want=$3 out got
  shift 3
  out=$(bash ./check-cert.sh "$@" 2>&1)
  got=$?
  if [ "$got" = "$code" ] && [[ $out == *"$want"* ]]; then
    echo "ok    $what"
  else
    echo "FAIL  $what (exit $got, wanted $code)"
    echo "$out"
    failed=1
  fi
}

site p256 prime256v1 18443
site p384 secp384r1 18444
site rsa rsa 18445
key alone prime256v1
openssl req -x509 -new -key "$work/alone.key" -subj "/CN=localhost" -days 2 -out "$work/alone.crt" 2>/dev/null
serve alone 18446
cat "$work/p384.crt" "$work/p384-ca.crt" >"$work/twice.crt"
serve p384 18447 -cert_chain "$work/twice.crt"
sleep 1

expect "P-256 authority is affected" 1 "P-256    <-- affected" localhost:18443
expect "P-384 authority is not, even with a P-256 site key" 0 "no P-256 authority found" localhost:18444
expect "RSA authority is not" 0 "RSA 2048 bit" localhost:18445
expect "a certificate on its own can't be judged" 2 "can't tell" localhost:18446
expect "several sites, one affected" 1 "needs a new certificate chain" localhost:18444 localhost:18443
expect "a full web address works" 0 "no P-256 authority found" https://localhost:18444/some/page
expect "a site that sends its own certificate twice" 0 "no P-256 authority found" localhost:18447
expect "nothing listening" 2 "Could not read a certificate" localhost:18499
expect "not a web address" 2 "doesn't look like a website address" "-bad;name"
expect "no arguments shows how to use it" 2 "Usage:"
exit "$failed"
