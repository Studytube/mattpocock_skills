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
