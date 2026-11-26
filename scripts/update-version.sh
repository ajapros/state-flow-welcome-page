#!/usr/bin/env bash
# Keep the versions on thefinito.org current. index.html marks them as
#   <b data-version="chenile">X.Y.Z</b>   latest org.chenile:chenile-parent on Maven Central
#   <b data-version="stm-cli">X.Y.Z</b>   latest release of ajapros/stm-cli (GitHub releases)
# Never downgrades (FORCE=1 overrides); a source that cannot be read leaves its version alone.
set -euo pipefail

PAGE="$(dirname "$0")/../index.html"

chenile="$(curl -fsSL https://repo1.maven.org/maven2/org/chenile/chenile-parent/maven-metadata.xml \
  | sed -n 's:.*<release>\(.*\)</release>.*:\1:p' | head -n1 || true)"
stmcli="$(curl -fsSL https://api.github.com/repos/ajapros/stm-cli/releases/latest \
  | sed -n 's/.*"tag_name": *"\([^"]*\)".*/\1/p' | head -n1 || true)"

bump() {
  local key="$1" version="$2" now
  if ! [[ "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then echo "$key: no valid release found (got '$version')"; return; fi
  now="$(sed -n "s:.*<b data-version=\"$key\">\([^<]*\)</b>.*:\1:p" "$PAGE" | head -n1)"
  if [[ "$now" == "$version" ]]; then echo "$key already $version"; return; fi
  if [[ -n "$now" && "${FORCE:-}" != "1" && "$(printf '%s\n%s\n' "$now" "$version" | sort -V | tail -n1)" == "$now" ]]; then
    echo "$key is $now (ahead of $version), not downgrading"; return
  fi
  local tmp; tmp="$(mktemp)"
  sed "s:<b data-version=\"$key\">[^<]*</b>:<b data-version=\"$key\">$version</b>:g" "$PAGE" > "$tmp" && mv "$tmp" "$PAGE"
  echo "$key: $now -> $version"
}

bump chenile "$chenile"
bump stm-cli "$stmcli"
