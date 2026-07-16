#!/usr/bin/env bash
# Install Chief Engineer without overwriting existing Claude Code configuration.
set -euo pipefail

usage() {
  cat <<'USAGE'
Usage: ./install.sh [--dry-run] [--project]

Installs the skill into CLAUDE_HOME (default: ~/.claude) so it is available in
every project. Use --project to install into ./.claude of the current directory
instead, scoping the skill to one repository.

The installer refuses to overwrite an existing target.
USAGE
}

dry_run=false
project_scope=false
while [[ $# -gt 0 ]]; do
  case "$1" in
    --dry-run) dry_run=true; shift ;;
    --project) project_scope=true; shift ;;
    -h|--help) usage; exit 0 ;;
    *) printf 'Unknown argument: %s\n' "$1" >&2; usage >&2; exit 64 ;;
  esac
done

repo_root=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)
skill_src="$repo_root/skill/chief-engineer"
[[ -f "$skill_src/SKILL.md" ]] || { printf 'Skill source is missing.\n' >&2; exit 66; }

if [[ "$project_scope" == true ]]; then
  claude_home="$(pwd -P)/.claude"
elif [[ -n "${CLAUDE_HOME:-}" ]]; then
  claude_home="$CLAUDE_HOME"
elif [[ -n "${HOME:-}" ]]; then
  claude_home="$HOME/.claude"
else
  printf 'Set CLAUDE_HOME because HOME is unavailable.\n' >&2
  exit 65
fi

skill_dst="$claude_home/skills/chief-engineer"
if [[ -e "$skill_dst" || -L "$skill_dst" ]]; then
  printf 'Refusing to overwrite existing target: %s\n' "$skill_dst" >&2
  exit 67
fi

if [[ "$dry_run" == true ]]; then
  printf 'Would install skill to %s\n' "$skill_dst"
  printf 'Would create a local repository allowlist beside it.\n'
  exit 0
fi

mkdir -p "$claude_home/skills"
claude_home=$(cd "$claude_home" && pwd -P)
skills_parent=$(cd "$claude_home/skills" && pwd -P)
case "$skills_parent" in
  "$claude_home"/*) ;;
  *) printf 'Refusing skills parent outside CLAUDE_HOME.\n' >&2; exit 68 ;;
esac

skill_dst="$skills_parent/chief-engineer"
cp -R "$skill_src" "$skill_dst"
cp "$skill_dst/references/approved-repo-roots.example.txt" \
  "$skill_dst/references/approved-repo-roots.local.txt"

printf 'Installed Chief Engineer to %s\n' "$skill_dst"
printf 'Next: add approved Git roots to %s\n' \
  "$skill_dst/references/approved-repo-roots.local.txt"
printf 'Then ask Claude to use the chief-engineer skill for a multi-task workload.\n'
