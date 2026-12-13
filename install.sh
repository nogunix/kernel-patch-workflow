#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-only
set -euo pipefail

SKILL_NAME="kernel-patch-workflow"
REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SRC_DIR="${REPO_DIR}/skills/${SKILL_NAME}"

AGENT="all"
MODE="symlink"
FORCE=0
UNINSTALL=0

usage() {
	cat <<EOF
Usage: $(basename "$0") [OPTIONS]

Install or uninstall the ${SKILL_NAME} Agent Skill.

Options:
  --agent <gemini|claude|codex|all>  Target agent(s) (default: all)
  --copy                             Copy files instead of symlinking
  --force                            Overwrite existing skill directory/symlink
  --uninstall                        Remove installed skill
  -h, --help                         Show this help message
EOF
}

while [[ $# -gt 0 ]]; do
	case "$1" in
		--agent)
			[[ $# -ge 2 ]] || { echo "Error: --agent requires an argument" >&2; exit 1; }
			AGENT="$2"
			shift 2
			;;
		--copy)
			MODE="copy"
			shift
			;;
		--force)
			FORCE=1
			shift
			;;
		--uninstall)
			UNINSTALL=1
			shift
			;;
		-h|--help)
			usage
			exit 0
			;;
		*)
			echo "Error: unknown option: $1" >&2
			usage >&2
			exit 1
			;;
	esac
done

TARGETS=()
case "${AGENT}" in
	gemini)
		TARGETS=("${HOME}/.gemini/config/skills/${SKILL_NAME}")
		;;
	claude)
		TARGETS=("${HOME}/.claude/skills/${SKILL_NAME}")
		;;
	codex)
		TARGETS=("${HOME}/.agents/skills/${SKILL_NAME}")
		;;
	all)
		TARGETS=(
			"${HOME}/.gemini/config/skills/${SKILL_NAME}"
			"${HOME}/.claude/skills/${SKILL_NAME}"
			"${HOME}/.agents/skills/${SKILL_NAME}"
		)
		;;
	*)
		echo "Error: invalid --agent '${AGENT}' (expected gemini, claude, codex, or all)" >&2
		exit 1
		;;
esac

if [[ ! -f "${SRC_DIR}/SKILL.md" ]]; then
	echo "Error: ${SRC_DIR}/SKILL.md not found" >&2
	exit 1
fi

for dest in "${TARGETS[@]}"; do
	if [[ "${UNINSTALL}" -eq 1 ]]; then
		if [[ -L "${dest}" || -d "${dest}" ]]; then
			rm -rf "${dest}"
			echo "Removed: ${dest}"
		else
			echo "Not installed: ${dest}"
		fi
		continue
	fi

	mkdir -p "$(dirname "${dest}")"

	if [[ -e "${dest}" || -L "${dest}" ]]; then
		if [[ "${FORCE}" -eq 1 ]]; then
			rm -rf "${dest}"
		else
			echo "Skipped (already exists, use --force to replace): ${dest}"
			continue
		fi
	fi

	if [[ "${MODE}" == "symlink" ]]; then
		ln -s "${SRC_DIR}" "${dest}"
		echo "Linked: ${dest} -> ${SRC_DIR}"
	else
		cp -R "${SRC_DIR}" "${dest}"
		echo "Copied: ${dest}"
	fi
done
