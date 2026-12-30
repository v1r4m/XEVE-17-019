#!/bin/sh
# XE 1.4.5 was written for PHP 5.2/5.3 and still passes a few arguments as f(&$x) at the call site.
# PHP 5.4 turned that into a compile error. The called functions already take those parameters by
# reference, so dropping the "&" at the call changes nothing. Every line touched is printed, and
# the build fails if any file still does not compile.
set -e
cd /var/www/html
lint() { php -n -d short_open_tag=1 -d display_errors=1 -l "$1" 2>&1; }
for f in $(find . -name '*.php'); do
  tries=0
  while msg=$(lint "$f" | grep 'Call-time pass-by-reference'); do
    line=${msg##* on line }
    before=$(sed -n "${line}p" "$f")
    sed -i "${line}"'s/\([(,][[:space:]]*\)&\$/\1$/g' "$f"
    tries=$((tries + 1))
    if [ "$before" = "$(sed -n "${line}p" "$f")" ] || [ "$tries" -gt 50 ]; then
      echo "could not fix $f:$line" >&2; exit 1
    fi
    echo "php56-compat: $f:$line"
  done
  if ! lint "$f" | grep -q '^No syntax errors'; then
    echo "still does not compile: $f" >&2; lint "$f" >&2; exit 1
  fi
done
