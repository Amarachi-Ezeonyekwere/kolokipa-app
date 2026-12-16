#!/usr/bin/env bash
# Pins every GitHub Action in .github/workflows to an immutable commit SHA.
# Tags can be moved after the fact (the March 2026 Trivy attack force-pushed
# existing tags to malicious code); a commit SHA cannot. Safe to re-run:
# references that are already pinned are skipped. Dependabot keeps pins current.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"

resolve() {  # $1 = owner/repo, $2 = tag -> prints the commit SHA
  local repo="$1" tag="$2" out sha t
  for t in "$tag" "v${tag#v}" "${tag#v}"; do
    out=$(git ls-remote "https://github.com/${repo}.git" "refs/tags/${t}" "refs/tags/${t}^{}" || true)
    sha=$(echo "$out" | awk '/\^\{\}$/ {print $1; exit}')   # annotated tags: use the peeled commit
    [ -z "$sha" ] && sha=$(echo "$out" | awk 'NR==1 {print $1}')
    if [ -n "$sha" ]; then echo "$sha"; return 0; fi
  done
  return 1
}

grep -rhoE 'uses: [A-Za-z0-9_.-]+/[A-Za-z0-9_./-]+@[A-Za-z0-9_.-]+' .github/workflows \
  | sed 's/^uses: //' | sort -u | while read -r ref; do
    path="${ref%@*}"; tag="${ref#*@}"
    [[ "$tag" =~ ^[0-9a-f]{40}$ ]] && continue
    repo=$(echo "$path" | cut -d/ -f1,2)
    sha=$(resolve "$repo" "$tag") || { echo "NOT FOUND: $ref (does that tag exist?)" >&2; exit 1; }
    sed -i "s|uses: ${path}@${tag}\$|uses: ${path}@${sha} # ${tag}|" .github/workflows/*.yml
    echo "pinned ${path}@${tag} -> ${sha}"
  done
