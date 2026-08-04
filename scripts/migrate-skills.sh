#!/usr/bin/env bash
set -euo pipefail

# Migrates .claude/skills/<domain>/<name>.md to .claude/skills/<name>/SKILL.md
# using `git mv` to preserve file history. Flat structure: skill names are
# already unique across domains. Does not modify file content or add
# frontmatter - that is a separate step.

cd "$(git rev-parse --show-toplevel)"

skills_root=".claude/skills"

if [ ! -d "$skills_root" ]; then
  echo "ERROR: $skills_root not found" >&2
  exit 1
fi

shopt -s nullglob

for domain_dir in "$skills_root"/*/; do
  domain="$(basename "$domain_dir")"

  for src in "$domain_dir"*.md; do
    name="$(basename "$src" .md)"
    dest_dir="$skills_root/$name"
    dest="$dest_dir/SKILL.md"

    if [ -e "$dest" ]; then
      echo "ERROR: $dest already exists, skipping $src" >&2
      continue
    fi

    echo "git mv: $src -> $dest"
    mkdir -p "$dest_dir"
    git mv "$src" "$dest"
  done
done

echo "Done. Review with: git status"
