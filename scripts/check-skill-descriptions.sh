#!/bin/sh
# Fails when a skill's SKILL.md "description" is longer than 1024 characters.
#
# claude.ai stores a longer description cut to 1024 characters (its marketplace
# sync only warns). The cut drops the end of the description, where the trigger
# phrases usually are, so the skill silently stops loading for those requests.
# Claude Code reads the full text, so a test there doesn't show the problem.
#
# Reads the files as staged (the index), which is HEAD in a CI checkout.
#
#   scripts/check-skill-descriptions.sh

MAX=1024

description_of() { # <git object spec> -> the frontmatter "description" value
  git show "$1" 2>/dev/null | tr -d '\r' | awk '
    NR == 1 && $0 != "---" { exit }
    NR > 1 && $0 == "---" { exit }
    block && /^[ \t]/ { sub(/^[ \t]+/, ""); out = out (out == "" ? "" : " ") $0; next }
    block { exit }
    /^description:/ {
      v = $0; sub(/^description:[ \t]*/, "", v)
      if (v ~ /^[>|][-+]?$/) { block = 1; next }
      if (v ~ /^".*"$/ || v ~ /^\047.*\047$/) v = substr(v, 2, length(v) - 2)
      out = v; exit
    }
    END { printf "%s", out }
  '
}

chars() { # stdin -> its length in characters (UTF-8): bytes minus continuation bytes
  input=$(cat)
  bytes=$(printf '%s' "$input" | wc -c)
  cont=$(printf '%s' "$input" | LC_ALL=C tr -cd '\200-\277' | wc -c)
  echo $((bytes - cont))
}

status=0
for file in $(git ls-files -- 'plugins/*/skills/*/SKILL.md'); do
  length=$(description_of ":$file" | chars)
  if [ "$length" -gt "$MAX" ]; then
    echo "error: $file: description is $length characters, more than $MAX." >&2
    echo "       claude.ai cuts it to $MAX, dropping its end. Shorten it." >&2
    status=1
  fi
done
exit $status
