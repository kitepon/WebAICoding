#!/usr/bin/env bash
# dev.toの状態台帳は devto-ledger branch にだけ置く（mainは保護されていて直pushできない）。
#   ledger.sh load           遠隔の台帳をrepo直下のcrossposted-devto.json（gitignore）へ写す
#   ledger.sh save <message> loadまたは前回saveの先端を親にして、変化があればpushする
# saveは再fetchしない。run中に入った手修正は、pushの拒否で気づけるようにする。
set -euo pipefail
cd "$(git -C "$(dirname "$0")" rev-parse --show-toplevel)"
file=crossposted-devto.json
branch=devto-ledger
ref=refs/ledger/tip

case "${1:-}" in
  load)
    git fetch --quiet origin "+refs/heads/$branch:$ref"
    git show "$ref:$file" > "$file.tmp"
    mv "$file.tmp" "$file"
    ;;
  save)
    message=${2:?commit messageが要る}
    blob=$(git hash-object -w "$file")
    if [ "$blob" = "$(git rev-parse "$ref:$file")" ]; then
      echo "No state change."
      exit 0
    fi
    tree=$(printf '100644 blob %s\t%s\n' "$blob" "$file" | git mktree)
    commit=$(git -c user.name="github-actions[bot]" \
      -c user.email="41898282+github-actions[bot]@users.noreply.github.com" \
      commit-tree "$tree" -p "$(git rev-parse "$ref")" -m "$message")
    git push origin "$commit:refs/heads/$branch"
    git update-ref "$ref" "$commit"
    ;;
  *)
    echo "使い方: ledger.sh load | save <message>" >&2
    exit 2
    ;;
esac
