#!/usr/bin/env bash
# Skill/adapter generator for this template.
#
# Usage:
#   ./tools/scripts/link-skills.sh              Regenerate .agents/skills/ (the COMMITTED,
#                                               provider-agnostic flat symlink layer).
#   ./tools/scripts/link-skills.sh <provider>   Also generate that provider's LOCAL adapters
#                                               (gitignored, never committed).
#   ./tools/scripts/link-skills.sh clean        Remove ALL generated provider adapters.
#                                               Never touches .agents/skills/ or organized-skills/.
#
# Supported providers:
#   claude   .claude/skills/* -> ../../.agents/skills/*  (+ CLAUDE.md -> AGENTS.md if missing;
#            Claude Code does not read AGENTS.md natively)
#   cursor   .cursorrules -> AGENTS.md  (legacy fallback; modern Cursor reads AGENTS.md natively)
#   copilot  .github/copilot-instructions.md -> ../AGENTS.md  (fallback; modern Copilot reads
#            AGENTS.md natively)
#
# To add a new provider:
#   1. Add its name to SUPPORTED_PROVIDERS below.
#   2. Add a case branch in generate_provider() creating its adapter files (prefer symlinks
#      into .agents/skills/ or to AGENTS.md).
#   3. Add the matching removal to clean_adapters().
#   4. Gitignore the adapter paths — generated adapters are local, never committed.
#
# Idempotent in every mode: running it twice changes nothing.
set -euo pipefail

SUPPORTED_PROVIDERS="claude cursor copilot"

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
agents_dir="$repo_root/.agents/skills"

# Remove a file only if it is an untracked symlink (i.e. something this script generated).
remove_generated() {
  local path="$1"
  if [ -L "$path" ] && ! git -C "$repo_root" ls-files --error-unmatch "${path#"$repo_root"/}" >/dev/null 2>&1; then
    rm "$path"
    echo "removed: ${path#"$repo_root"/}"
  fi
}

link_agnostic_layer() {
  mkdir -p "$agents_dir"
  find "$agents_dir" -maxdepth 1 -type l -delete

  shopt -s nullglob
  local linked=0 skill_dir name domain
  for skill_md in "$repo_root"/organized-skills/*/*/SKILL.md; do
    skill_dir="$(dirname "$skill_md")"
    name="$(basename "$skill_dir")"
    domain="$(basename "$(dirname "$skill_dir")")"
    if [ -e "$agents_dir/$name" ] && [ ! -L "$agents_dir/$name" ]; then
      echo "skip: '$name' already exists in .agents/skills as a real file/directory" >&2
      continue
    fi
    ln -sfn "../../organized-skills/$domain/$name" "$agents_dir/$name"
    linked=$((linked + 1))
  done
  echo "agnostic layer: $linked skill(s) linked into .agents/skills/ (committed)"
}

generate_provider() {
  local provider="$1"
  case "$provider" in
    claude)
      local claude_dir="$repo_root/.claude/skills" count=0
      mkdir -p "$claude_dir"
      find "$claude_dir" -maxdepth 1 -type l -delete
      for entry in "$agents_dir"/*; do
        [ -L "$entry" ] || continue
        local name
        name="$(basename "$entry")"
        ln -sfn "../../.agents/skills/$name" "$claude_dir/$name"
        count=$((count + 1))
      done
      echo "claude: $count skill symlink(s) generated in .claude/skills/ (gitignored)"
      if [ ! -e "$repo_root/CLAUDE.md" ]; then
        ln -s AGENTS.md "$repo_root/CLAUDE.md"
        echo "claude: CLAUDE.md -> AGENTS.md created at repo root"
      fi
      ;;
    cursor)
      if [ ! -e "$repo_root/.cursorrules" ]; then
        ln -s AGENTS.md "$repo_root/.cursorrules"
        echo "cursor: .cursorrules -> AGENTS.md created (legacy fallback; modern Cursor reads AGENTS.md natively)"
      else
        echo "cursor: .cursorrules already present, nothing to do"
      fi
      ;;
    copilot)
      mkdir -p "$repo_root/.github"
      if [ ! -e "$repo_root/.github/copilot-instructions.md" ]; then
        ln -s ../AGENTS.md "$repo_root/.github/copilot-instructions.md"
        echo "copilot: .github/copilot-instructions.md -> ../AGENTS.md created (fallback; modern Copilot reads AGENTS.md natively)"
      else
        echo "copilot: .github/copilot-instructions.md already present, nothing to do"
      fi
      ;;
    *)
      echo "error: unknown provider '$provider'. Supported: $SUPPORTED_PROVIDERS (or 'clean')" >&2
      exit 1
      ;;
  esac
}

clean_adapters() {
  if [ -d "$repo_root/.claude/skills" ]; then
    find "$repo_root/.claude/skills" -maxdepth 1 -type l -delete
    rmdir --ignore-fail-on-non-empty "$repo_root/.claude/skills" "$repo_root/.claude" 2>/dev/null || true
    echo "removed: .claude/skills symlinks"
  fi
  remove_generated "$repo_root/CLAUDE.md" # only if untracked (the committed symlink stays)
  remove_generated "$repo_root/.cursorrules"
  remove_generated "$repo_root/.github/copilot-instructions.md"
  echo "clean: provider adapters removed (.agents/skills/ and organized-skills/ untouched)"
}

mode="${1:-}"
case "$mode" in
  "")
    link_agnostic_layer
    ;;
  clean)
    clean_adapters
    ;;
  *)
    case " $SUPPORTED_PROVIDERS " in
      *" $mode "*) ;;
      *)
        echo "error: unknown provider '$mode'. Supported: $SUPPORTED_PROVIDERS (or 'clean')" >&2
        exit 1
        ;;
    esac
    link_agnostic_layer
    generate_provider "$mode"
    ;;
esac
