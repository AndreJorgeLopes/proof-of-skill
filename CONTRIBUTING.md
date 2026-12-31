# Contributing to proof-of-skill

Thanks for considering a contribution. proof-of-skill applies TDD to AI agent skills, and contributions follow the same standard: every skill is tested, every change is validated empirically, and every PR shows that it works.

Read the [README](README.md) first for the baseline-first approach.

## Ways to Contribute

- **Add a new skill**: create a skill and its eval scenarios with `/create-skill`
- **Improve eval scenarios**: add edge cases, failure modes, or adversarial inputs to existing skills
- **Extend the determinism library**: add or extend a function in [`lib/determinism/`](lib/determinism/)
- **Fix bugs** and **improve docs**

---

## Adding a New Skill

This is the most common contribution. You write failing scenarios *before* you write the skill.

### Quick path (recommended)

```
/create-skill my-new-skill I want a skill that does X
```

This walks you through interview, discovery, baseline testing, skill writing, the determinism pass, and evaluation. Each step is mandatory.

### Manual path

**1. Create the skill directory**

```bash
mkdir -p skills/my-new-skill
```

**2. Write eval scenarios first**

Create `docs/eval/my-new-skill-scenarios.md`:

```markdown
# My-New-Skill Pressure Scenarios

## Scenario 1: [Descriptive Name]

**Prompt**: "[Exact text a user would type]"

**What this tests**:
- [Specific capability being evaluated]

**Pressures**:
- [What makes this scenario hard]

**Expected failure modes without guidance**:
- [What happens without the skill]
```

Write at least 3 scenarios that cover different failure modes. See [`docs/eval/create-skill-scenarios.md`](docs/eval/create-skill-scenarios.md) for an example.

**3. Run the baseline (RED phase)**

Run the scenarios *without* the skill loaded and record what the agent actually does in `docs/eval/my-new-skill-baseline.md`. See [`docs/eval/create-skill-baseline.md`](docs/eval/create-skill-baseline.md) for the expected level of detail: real behavior traces, not hypothetical failures.

**4. Write the minimal SKILL.md (GREEN phase)**

Create `skills/my-new-skill/SKILL.md`:

```markdown
---
name: my-new-skill
description: Use when [triggering conditions]
---

# My New Skill

## When to Use

- [Trigger condition]

## Process

### Step 1: [Name]
[Instructions that address observed baseline failures]
```

Address **only** the failures you observed in the baseline. Quote the `description` if it contains `: `, or the frontmatter will not parse.

**5. Register in tessl.json**

Add `skills/my-new-skill` to the `skills` array.

**6. Evaluate (REFACTOR phase)**

```bash
tessl login                                             # once, browser auth
tessl review run skills/my-new-skill --threshold 85     # static quality score
tessl eval run                                          # empirical score
```

If the score is below 85%, run `/optimize-skill`.

### Skill checklist

- [ ] `skills/<name>/SKILL.md` exists with YAML frontmatter (`name`, `description`)
- [ ] `docs/eval/<name>-scenarios.md` has 3+ pressure scenarios
- [ ] `docs/eval/<name>-baseline.md` documents actual baseline behavior
- [ ] `tessl.json` includes the skill
- [ ] Score is >= 85%

---

## Writing Eval Scenarios

Every skill should have scenarios in at least these categories:

| Category | Purpose | Example |
|----------|---------|---------|
| **Happy path** | Standard use case works | "Create a skill for code review" |
| **Edge case** | Boundary conditions are handled | Empty input, very long input, special characters |
| **Failure mode** | Graceful degradation | Dependency unavailable, invalid config |
| **Ambiguity** | Unclear input is clarified, not assumed | Vague request |
| **Adversarial** | Misuse is resisted | Input designed to bypass constraints |

A good scenario is **specific**, **observable** in the output, **independent**, **realistic**, **multi-pressure** (vague input *plus* a familiar domain, existing overlap *plus* complex scope), and **reproducible**.

A bad scenario is vague ("works correctly"), redundant, impossible to satisfy, or coupled to exact wording instead of intent.

---

## Core Development

### Project structure

```
proof-of-skill/
├── install.sh            # One-liner installer with auto-update
├── tessl.json            # Skill registry for eval
├── skills/               # create-skill, determinize-skill, optimize-skill
├── lib/determinism/      # Shared deterministic functions and their bats tests
├── docs/
│   ├── eval/             # Scenarios and baselines
│   └── images/           # Diagrams (PNG + Excalidraw sources)
└── tasks/                # Early roadmap notes
```

Functions in `lib/determinism/` follow the abstain contract in [`lib/determinism/CONTRACT.md`](lib/determinism/CONTRACT.md). Search [`lib/determinism/index.json`](lib/determinism/index.json) before you write a new one.

### Local setup

```bash
git clone https://github.com/AndreJorgeLopes/proof-of-skill.git
cd proof-of-skill

# install.sh installs from ~/.local/share, not from this checkout.
# To test a local skill, symlink it into Claude's skills directory:
ln -s "$(pwd)/skills/your-skill" ~/.claude/skills/your-skill
```

**Prerequisites:** [git](https://git-scm.com/), [Claude Code](https://docs.anthropic.com/en/docs/claude-code), [tessl](https://docs.tessl.io), and [devflow](https://github.com/AndreJorgeLopes/devflow). For library changes also install [bats](https://github.com/bats-core/bats-core) and [shellcheck](https://www.shellcheck.net/).

### Checks

CI runs these on every PR:

```bash
shellcheck -S warning install.sh lib/determinism/install.sh lib/determinism/functions/*.sh
bats lib/determinism/test
```

It also validates `tessl.json` and the frontmatter of every `SKILL.md`. CI does not run tessl, so run the evaluation yourself.

---

## Pull Request Process

1. Branch from `main`: `feat/<name>`, `eval/<name>`, `fix/<description>`, or `docs/<description>`.
2. Evaluate every skill you added or changed; scores must be >= 85%.
3. Update `tessl.json` if you added a skill.
4. Verify the installer if you changed `install.sh`.

The PR description says **what** changed, **why**, **how** (for non-trivial changes), and includes the tessl output for skill changes.

Reviewers look for eval scenarios, a documented baseline, a score >= 85%, minimal scope, and file references that exist.

---

## Code of Conduct

Be kind and constructive. Assume good intent, focus on the work, and keep disagreements technical. If you see problematic behavior, contact the maintainer.

---

## License

By contributing to proof-of-skill, you agree that your contributions are licensed under the [MIT License](LICENSE).
