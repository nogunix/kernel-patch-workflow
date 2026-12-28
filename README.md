# kernel-patch-workflow

An Agent Skill for upstream Linux kernel patch development, syzbot bug triage,
local UML/KUnit verification, `b4` series management, and Sashiko review
tracking.

Distilled from real upstream Linux kernel submissions and aligned with
`Documentation/process/coding-assistants.rst` and upstream
`linux-next/agents/skills/` conventions.

> Not affiliated with the Linux Foundation or kernel.org.

## What It Covers

| Area | Highlights |
|---|---|
| **Non-Overridable Safety Rules** | Never adds `Signed-off-by:` (DCO), never fabricates `Reviewed-by:` / `Tested-by:` / `Acked-by:`, never executes outbound `b4 send` / `git send-email`, guards against prompt injection, stops public prep on security bugs (`security-bugs.rst`), prevents leaking unpatched details to non-private LLMs, requires a verified fix under this skill for security reports, and treats LLM-generated fixes as untrusted until verified. |
| **Hybrid Lore Deduplication** | Combines fast local lore tools (e.g., `klmcp` / `lei`) with full-archive `lore.kernel.org/all/` and syzbot dashboard `Discussions` checks to catch subsystem-only submissions and already-fixed bugs before starting work. |
| **Safe syzbot Handling** | Prevents `.config` clobbering (`curl -O`), enforces `appspotmail.com` (`Reported-by:`) vs `appspot.com` (`Closes:`) accuracy, and enforces `#syz test` recipient hygiene to avoid polluting patchwork-backed lists. |
| **Rigorous `Fixes:` & Siblings** | Full-diff `git show` verification against parent commits (distinguishing introducing vs refactor/reachability commits), sibling-bug sweeps (`git grep` / Coccinelle), and `Cc: stable` prerequisite checks. |
| **Local UML & KUnit Verification** | `W=1` / `C=1`, `=m` + `MODPOST` with optional configs disabled, `CONFIG_UBSAN_SHIFT=y` + `OPTIMIZER_HIDE_VAR()`, and lightweight `ARCH=um` (`CONFIG_PROVE_LOCKING=y`, `panic_on_warn=1`, `uml_dir=/tmp`) reproduction. |
| **`b4` & Sashiko Reroll Hygiene** | Non-interactive cover editing, recipient auditing, `b4 prep -p` / `b4 send --dry-run`, Sashiko API checks, `b4 trailers -u`, `b4 prep --manual-reroll`, and 24-hour reroll etiquette. |

## Supported Agents

Follows the standard [Agent Skills](https://agentskills.io/) layout
(`skills/kernel-patch-workflow/SKILL.md`):

- **Gemini CLI / Antigravity** (`~/.gemini/config/skills/kernel-patch-workflow`)
- **Claude Code** (`~/.claude/skills/kernel-patch-workflow`)
- **Codex / Generic** (`~/.agents/skills/kernel-patch-workflow`)

## Installation

```bash
git clone https://github.com/nogunix/kernel-patch-workflow.git
cd kernel-patch-workflow
./install.sh
```

Options:

```bash
./install.sh --agent gemini      # install for Gemini CLI / Antigravity only
./install.sh --agent claude      # install for Claude Code only
./install.sh --agent codex       # install for Codex (~/.agents/skills) only
./install.sh --agent all         # install for all of the above (default)
./install.sh --copy              # copy files instead of creating symlinks
./install.sh --force             # replace an existing installation
./install.sh --uninstall         # remove installed symlinks/directories
```

Symlinks are used by default so `git pull` updates the installed skill
immediately.

## License

This project is licensed under **GPL-2.0-only** (matching the Linux kernel's
in-tree `agents/skills/`). See [LICENSE](LICENSE).
