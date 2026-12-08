#!/usr/bin/env bash
set -euo pipefail

# Regenerates .agents/skills/ from two checkouts. From mattpocock/skills the
# promoted buckets (skills/engineering and skills/productivity) are flattened
# into .agents/skills/<skill-name>/ so harnesses that only scan the fixed
# .agents/skills root, one level deep, discover them. Devin Cloud is one of
# those: it indexes SKILL.md files from a repo's committed contents, so the
# mirror has to be real files rather than symlinks. From humanlayer/skills
# only the skills named in EXTRA_SKILLS are copied.
#
# Usage: sync-agents-skills.sh <mattpocock-checkout> <humanlayer-checkout>
# Each is a clone of the repository at the version to mirror. This is what
# .github/workflows/sync-skills.yml runs; there is normally no reason to run
# it by hand.

if [ $# -lt 2 ]; then
  echo "usage: $0 <mattpocock-checkout> <humanlayer-checkout>" >&2
  exit 1
fi
SRC="$1"
EXTRA_SRC="$2"
if [ ! -d "$SRC/skills" ]; then
  echo "error: '$SRC' has no skills/ directory." >&2
  exit 1
fi

REPO="$(cd "$(dirname "$0")/.." && pwd)"
DEST="$REPO/.agents/skills"
BUCKETS=("engineering" "productivity")
EXTRA_SKILLS=("plugins/show-me/skills/show-me")

rm -rf "$DEST"
mkdir -p "$DEST"

for bucket in "${BUCKETS[@]}"; do
  while IFS= read -r -d '' skill_md; do
    src="$(dirname "$skill_md")"
    name="$(basename "$src")"
    if [ -e "$DEST/$name" ]; then
      echo "error: duplicate skill name '$name' ($src)." >&2
      exit 1
    fi
    cp -R "$src" "$DEST/$name"
    echo "mirrored $bucket/$name"
  done < <(find "$SRC/skills/$bucket" -name SKILL.md -not -path '*/node_modules/*' -print0 | sort -z)
done

for extra in "${EXTRA_SKILLS[@]}"; do
  src="$EXTRA_SRC/$extra"
  name="$(basename "$src")"
  if [ ! -f "$src/SKILL.md" ]; then
    echo "error: '$src' has no SKILL.md." >&2
    exit 1
  fi
  if [ -e "$DEST/$name" ]; then
    echo "error: duplicate skill name '$name' ($src)." >&2
    exit 1
  fi
  cp -R "$src" "$DEST/$name"
  # the MIT terms of humanlayer/skills travel with the copy
  cp "$EXTRA_SRC/LICENSE" "$DEST/$name/LICENSE"
  echo "mirrored humanlayer $name"
done

cat > "$DEST/README.md" <<'EOF'
# .agents/skills

Generated mirror, produced by
[`scripts/sync-agents-skills.sh`](../../scripts/sync-agents-skills.sh) via the
`Sync skills from upstream` workflow. It has two sources:

- the promoted skills in
  [mattpocock/skills](https://github.com/mattpocock/skills);
- `show-me` from [humanlayer/skills](https://github.com/humanlayer/skills).

mattpocock/skills groups skills into bucket folders (`engineering/`,
`productivity/`), which puts every `SKILL.md` one level deeper than harnesses
that scan `.agents/skills/<skill-name>/SKILL.md` expect. This directory
flattens them so those harnesses, Devin Cloud among them, discover the skills
straight from the repository.

Do not edit anything here: the next sync overwrites it. Propose skill changes
in the source repository instead. `../UPSTREAM_VERSION` and
`../HUMANLAYER_VERSION` record the versions this mirror was generated from.
EOF

echo "wrote $DEST/README.md"
