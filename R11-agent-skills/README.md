# R11: Ship agent skills with your Dart package

Code and logs for the article "Your Dart Package Can Now Teach AI Agents".

Measured on 2026-12-01 with Flutter 3.50.1 / Dart 3.14.0, `skills` 1.0.4 and `skills_lint` 0.5.3+1.

## What's here

- `tiny_retry/`: a small retry package (not published) with one valid skill in `skills/tiny-retry-usage/`.
- `broken_skills/`: the two broken skills from the article. Copy them into `tiny_retry/skills/` to reproduce:
  - `retry-backoff`: no package prefix. `skills get` skips it with a warning. `skills_lint` only flags it with `--published-skill-name`.
  - `tiny_retry-testing`: frontmatter name doesn't match the folder and there's no description. `skills get` installs it anyway. `skills_lint` flags it by default.
- `survey/`: the package lists and `check.sh`, which downloads a package's latest archive from pub.dev and counts `skills/*/SKILL.md`.
- `results/`: every log from the run. `results/real/` has `skills_lint` output for the packages that ship skills.

## Try it

```sh
# In the package: check your skills like pub.dev users will get them
cd tiny_retry
dart run skills_lint@ -d skills --published-skill-name --check-relative-paths --pub-archive-includes-skill

# In an app that depends on tiny_retry (path dependency):
dart run skills@ get --all --agent claude
dart run skills@ list
dart run skills@ prune --all --agent claude
```

Survey one package:

```sh
./survey/check.sh get_it   # prints: get_it 1
```
