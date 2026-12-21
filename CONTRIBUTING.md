# Contributing to MyWorkout

Thank you for your interest in improving MyWorkout. This guide explains the
branching model, commit conventions, quality requirements, and review process
used in this repository. Please read it before opening a pull request (PR).

MyWorkout is a Flutter application that plans and tracks personal workouts. All
user data is stored locally on the device.

## Table of Contents

- [Project Overview](#project-overview)
- [Branching Strategy](#branching-strategy)
- [Branch Workflow](#branch-workflow)
- [Commit Convention](#commit-convention)
- [Pull Request Process](#pull-request-process)
- [Coding Standards](#coding-standards)
- [Testing Requirements](#testing-requirements)
- [Code Review Requirements](#code-review-requirements)
- [Security Guidelines](#security-guidelines)
- [Release Automation](#release-automation)
- [GitHub Rulesets Recommendations](#github-rulesets-recommendations)

## Project Overview

- **Framework:** Flutter 3.50.3 (stable) with Dart SDK `^3.14.3`.
- **Linting:** `flutter_lints` configured in `analysis_options.yaml`.
- **Targets:** Android (primary release target), iOS, web, and desktop.

| Path | Purpose |
| --- | --- |
| `lib/screens/` | App screens and user flows |
| `lib/widgets/` | Reusable UI components |
| `lib/services/` | State, persistence, notifications, audio |
| `lib/models/` | Domain models |
| `lib/data/` | Seed data and the exercise library |
| `lib/theme/`, `lib/utils/`, `lib/config/` | Theme, formatters, environment config |
| `test/` | Widget and unit tests |
| `tool/` | Maintenance scripts for generated assets |
| `.github/` | Workflows, release script, PR and issue templates |

`WorkoutRepository` (`lib/services/workout_repository.dart`) is the single
source of truth for workout data. It is a `ChangeNotifier` exposed to the widget
tree through `AppScope` and persists data via `StorageService`
(`SharedPreferences`).

## Branching Strategy

The repository uses **three long-lived branches**: `main`, `dev`, and `docs`.
Do not create additional permanent branches.

| Branch | Purpose | How changes arrive |
| --- | --- | --- |
| `main` | Production branch. Contains only stable, release-ready code. | Reviewed PR from `dev` or `docs`, plus automated release commits from GitHub Actions. |
| `dev` | Development branch. All features, bug fixes, and refactoring are integrated here. | PR from short-lived topic branches. |
| `docs` | Documentation branch. README, technical docs, and documentation updates. | Commits directly on `docs` or PR into `docs`. |

### Short-Lived Topic Branches

To open PRs against `dev` (or `docs`), you may create short-lived working
branches from the target branch. They are not permanent and must be deleted
after merging:

- Name format: `<type>/<short-kebab-description>`, for example
  `feat/workout-history`, `fix/timer-calculation`, `refactor/workout-service`,
  `docs/installation-notes`, `chore/update-dependencies`.
- Keep one topic per branch.
- Rebase or merge the target branch into your topic branch to resolve conflicts;
  never force-push `main`, `dev`, or `docs`.

## Branch Workflow

### Application Changes (`dev`)

1. Sync your local `dev` branch with `origin/dev`.
2. Create a short-lived topic branch from `dev`.
3. Implement your change using [Conventional Commits](#commit-convention).
4. Run the checks in [Testing Requirements](#testing-requirements).
5. Push the topic branch and open a PR **into `dev`**. Fill in the PR template.
6. Address review feedback, then squash-merge the PR into `dev` and delete the
   topic branch. The PR title becomes the squashed commit subject, so it must
   follow Conventional Commits.
7. Verify the integrated result on `dev`, including any manual checks needed
   for the feature or fix.
8. Promote `dev` to `main` through a separate PR (`dev` → `main`). Use a
   **merge commit** (not squash) so each Conventional Commit is preserved for
   the release script. Merge only after testing and verification succeed.
9. After a release, merge `main` back into `dev` (merge commit) to keep the
   generated `CHANGELOG.md` and release commits in sync.

### Documentation Changes (`docs`)

1. Make documentation changes on the `docs` branch. Commit directly to `docs`
   for small or incremental updates, or open a PR into `docs` for larger
   changes.
2. Use the `docs:` commit type for documentation commits.
3. Open a PR from `docs` into `main` when the documentation is ready to
   publish. Fill in the PR template and select `main` as the base branch.
4. Merge using a merge commit.

Documentation changes that are required by a code change (for example, README
updates for a new feature) may be included in the same `dev` PR. Purely
documentation work belongs on the `docs` branch.

Pull request CI ignores changes limited to `docs/**` and root-level `*.md`
files, but pushes to `main` always run the test job. Documentation commits are
ignored by the release script, so a docs-only merge does not create a version
bump or tag. Changes under `.github/` still trigger pull request CI. The PR
title check runs on every pull request, including documentation-only PRs.

### Rules for All Branches

- Never develop directly on `main` and never push commits directly to `main`.
  The only exception is the automated release workflow.
- Avoid direct merges without review and passing checks.
- Never force-push or rewrite history on `main`, `dev`, or `docs`.

## Commit Convention

This repository follows [Conventional Commits](https://www.conventionalcommits.org/):

```text
<type>(<optional scope>)!: <description>
```

### Allowed Types

| Type | Use for | Release impact |
| --- | --- | --- |
| `feat` | A new feature | Minor version bump; listed under **Features** |
| `fix` | A bug fix | Patch version bump; listed under **Bug Fixes** |
| `refactor` | Code restructuring without behavior change | Patch version bump; listed under **Code Improvements** |
| `docs` | Documentation changes | Ignored by the release script |
| `style` | Formatting-only changes (no logic change) | Ignored by the release script |
| `test` | Adding or updating tests | Ignored by the release script |
| `chore` | Maintenance, tooling, dependency updates | Ignored by the release script |
| `perf` | Performance optimization | Patch version bump; listed under **Performance** |
| `build` | Build system or build configuration changes | Ignored by the release script |
| `ci` | CI/CD workflow or script changes | Ignored by the release script |

### Breaking Changes

Add `!` after the type or scope, and/or a `BREAKING CHANGE:` footer in the commit
body. Breaking changes trigger a **major** version bump and are listed under
**Breaking Changes** in the changelog.

```text
feat(history)!: replace workout summary format

BREAKING CHANGE: stored history entries are migrated to the new schema.
```

### Examples

- `feat: add workout history`
- `fix: resolve timer calculation`
- `docs: update installation guide`
- `refactor: simplify workout service`
- `feat(history): add weekly summary`
- `fix(timer): correct countdown after pause`

### Commit Message Rules

- Use the imperative mood and a lowercase description, without a trailing period.
- Keep the subject concise (aim for 72 characters or fewer).
- Explain **why** the change is needed in the commit body when it is not obvious.
- Put issue references in the footer, for example `Refs: #12` or `Closes: #12`.
- Use an optional scope in parentheses to identify the affected area, for
  example `feat(history): ...`.

### Commit Subjects and Releases

The release script reads commit subjects that match
`type(optional-scope)!: description` on `main` since the last `v*` tag. Because
topic branches are squash-merged into `dev`, the **PR title** must follow
Conventional Commits. Because `dev` is merged into `main` with a merge commit,
the individual commits from `dev` reach `main` intact and are categorized
correctly. Unknown types are ignored by the release script.

Do not hand-edit `CHANGELOG.md` in normal development; it is generated by the
release workflow.

## Pull Request Process

| Source → Target | Use for | Merge method |
| --- | --- | --- |
| Topic branch → `dev` | Features, fixes, refactors, tests, chores, build and CI changes | Squash merge |
| `dev` → `main` | Release promotion after testing and verification | Merge commit |
| `docs` → `main` | Documentation-only updates | Merge commit |
| Topic branch → `docs` | Larger documentation changes (optional) | Squash or merge commit |

### Guidelines

- Open PRs from a short-lived topic branch into `dev`, or from `dev` / `docs`
  into `main`. Do not open topic-branch PRs directly against `main`.
- Use a PR title that follows Conventional Commits. For `docs` → `main`, use a
  `docs:` title. The `PR Title Check` workflow validates the title
  automatically.
- Keep PRs focused and reasonably small. Split unrelated changes into separate
  PRs.
- Fill in `.github/PULL_REQUEST_TEMPLATE.md`, including the target branch, type
  of change, testing evidence, and checklist.
- Include screenshots or recordings for UI changes.
- Mark work-in-progress PRs as drafts until they are ready for review.
- Link related issues (for example, `Closes: #12`).
- Resolve all review conversations and make sure required checks pass before
  merging.
- Delete short-lived topic branches after merging.

## Coding Standards

- Follow the existing project architecture and patterns. Place UI in
  `lib/screens/` and `lib/widgets/`, state and business logic in
  `lib/services/`, domain types in `lib/models/`, and static data in
  `lib/data/`.
- Access shared workout state through `AppScope` and `WorkoutRepository` instead
  of creating duplicate state holders.
- Write modular, readable, and maintainable code. Prefer small widgets and
  focused functions with clear responsibilities.
- Avoid code duplication. Extract reusable widgets, helpers, or services when
  logic is repeated.
- Follow `flutter_lints` from `analysis_options.yaml` and resolve analyzer
  warnings and errors. Do not disable lint rules for entire files; targeted
  `// ignore:` comments must be justified and kept minimal.
- Format only the Dart files you change with `dart format <file>`. Do not
  reformat unrelated files or the entire repository in the same PR, as this
  creates noisy diffs.
- Keep user-facing copy consistent with the existing Indonesian UI. Code
  identifiers, comments, commit messages, and documentation are written in
  English.
- Do not commit build outputs, generated caches, or files excluded by
  `.gitignore`.
- When updating generated assets (for example exercise illustrations or
  launcher icons), use the scripts in `tool/` and commit the generated output
  together with the source change.

### Dependencies

- Do not add a new dependency without a clear reason. Prefer the Flutter SDK and
  packages already declared in `pubspec.yaml`.
- Before adding a package, check that it is actively maintained, supports the
  project's Flutter/Dart versions, and has an appropriate license.
- Explain the reason for the dependency (and any alternatives considered) in the
  PR description.
- Run `flutter pub get` and commit the updated `pubspec.lock` with the change.
- Remove dependencies that are no longer used in the same PR.

## Testing Requirements

Before opening a PR, run the following from the repository root:

```bash
flutter pub get
flutter analyze
flutter test
dart format <changed-dart-files>
```

To verify formatting without modifying files:

```bash
dart format --output=none --set-exit-if-changed <changed-dart-files>
```

### Testing Guidelines

- Add or update tests under `test/` for new behavior and bug fixes. Bug fixes
  should include a regression test when practical.
- Keep tests deterministic and isolated:
  - Use `SharedPreferences.setMockInitialValues({})` for storage.
  - Use `AppConfig.overrideForTesting(...)` to select the test environment.
  - Avoid real network calls, real clocks, and real audio or notification
    side effects.
- Give tests descriptive names that state the expected behavior.
- For changes affecting Android build configuration, native code, or
  dependencies, verify a release build locally when possible:

```bash
flutter build apk --release --split-per-abi --dart-define=APP_ENV=production
```

### Continuous Integration

- `.github/workflows/deploy.yml` (`CI & Release`) runs `flutter analyze` and
  `flutter test` on PRs targeting `main`, pushes to `main`, and `v*` tags. It
  uses Flutter 3.50.3 and Java 17.
  - On pushes to `main` with releasable changes, the `release` job
    (`Tag, build & publish release`) updates the changelog, pushes a release
    commit and tag, builds split-ABI release APKs, and publishes a GitHub
    Release.
  - On `v*` tags, the `release-tag` job (`Build & publish tagged release`)
    builds and publishes the release from the matching changelog section.
  - The workflow can also be started manually with `workflow_dispatch`.
- `.github/workflows/pr-title.yml` (`PR Title Check`) validates that PR titles
  follow Conventional Commits (`Validate conventional title`).
- Pull request CI for `deploy.yml` ignores changes under `docs/**` and
  root-level `*.md` files; pushes to `main` are always tested to keep release
  builds reliable. `PR Title Check` runs on all pull requests.
- No test or build workflow currently runs automatically on PRs targeting
  `dev` or on pushes to `dev` / `docs`; only `PR Title Check` runs on all pull
  requests. Run the local checks above before opening any PR, and verify
  changes on `dev` before promoting them to `main`.
- Do not add duplicate CI/CD workflows. Changes to existing workflows or scripts
  follow the normal `dev` workflow and must be described in the PR.

## Code Review Requirements

- Every PR into `dev` or `main` requires review before merging. At least one
  approval from a maintainer is required for `main`; one approval is
  recommended for `dev`.
- Authors must self-review their diff, fill in the PR template, and ensure
  checks pass before requesting review.
- Reviewers should check:
  - Correctness and edge cases
  - Adherence to the existing architecture and coding standards
  - Modularity, readability, and absence of duplicated logic
  - Test coverage and test quality
  - Security and privacy implications
  - Updated documentation where needed
  - Scope: unrelated changes are moved to separate PRs
- All review conversations must be resolved before merging. Re-request review
  after making substantial changes.
- Do not merge a PR with failing required checks or unresolved blocking
  feedback. Maintainers should avoid merging their own PRs without another
  reviewer when a reviewer is available.
- Documentation PRs (`docs` → `main`) are reviewed for accuracy, clarity, and
  consistency with the current app behavior and workflow.

## Security Guidelines

- Never commit credentials, API keys, tokens, passwords, private keys, or
  signing material to the repository.
- Android signing files (`android/key.properties`, `*.jks`, `*.keystore`) and
  `local.properties` are covered by `android/.gitignore`. Do not rely on ignore
  rules alone: never stage or commit secrets, and do not create `.env` files in
  the repository.
- Values passed with `--dart-define` are compiled into the application binary
  and are not a secure place for secrets.
- Use GitHub Actions secrets for CI credentials and keep workflow permissions
  minimal.
- MyWorkout stores workout and profile data locally on the device. Do not add
  analytics, tracking, or network transmission of user data without explicit
  maintainer approval, documentation, and a privacy review.
- Do not include real personal data, credentials, or sensitive logs in tests,
  fixtures, screenshots, issues, or PRs. Redact information before posting.
- Review new dependencies and workflow changes for supply-chain risk. Be
  especially careful with PRs that modify `.github/workflows/` or scripts that
  run with write permissions.
- Handle persisted or user-supplied data defensively and avoid logging sensitive
  information.

### Reporting Vulnerabilities

Do not report security vulnerabilities through public issues or pull requests.
Use the repository's **Security → Report a vulnerability** (GitHub private
vulnerability reporting) feature or contact the maintainers privately. Include
reproduction steps, affected versions, and potential impact. Do not test against
other users' devices or data.

## Release Automation

When commits are pushed to `main`, the `release` job in
`.github/workflows/deploy.yml` runs `.github/scripts/release.mjs`:

1. It reads Conventional Commits on `main` since the last `v*` tag.
2. It determines the next semantic version: `feat` → minor; `fix`, `perf`, and
   `refactor` → patch; `!` or `BREAKING CHANGE:` → major. Documentation and
   maintenance types (`docs`, `chore`, `style`, `test`, `ci`, `build`) are
   ignored.
3. When releasable changes exist, it prepends the new section to `CHANGELOG.md`,
   commits `chore(release): vX.Y.Z`, pushes the annotated tag `vX.Y.Z`, and
   pushes the release commit to `main`.
4. In the same run, it builds split-ABI release APKs and publishes a GitHub
   Release using the new changelog section as release notes.

Manually pushed `v*` tags trigger the `release-tag` job, which builds and
publishes a release from the matching `CHANGELOG.md` section.

Release versioning is tracked through git tags and `CHANGELOG.md`; the workflow
does not modify `pubspec.yaml`. Do not delete or move release tags, and do not
hand-edit `CHANGELOG.md` in normal development.

## GitHub Rulesets Recommendations

Configure branch rulesets manually in **Settings → Rules → Rulesets**. The three
branches have different needs; do not apply identical protection to all of
them.

| Setting | `main` | `dev` | `docs` |
| --- | --- | --- | --- |
| Require pull request before merging | Yes | Yes | No (flexible) |
| Required approvals | 1 | 1 recommended | None |
| Dismiss stale approvals on new commits | Recommended | Recommended | N/A |
| Require conversation resolution | Recommended | Recommended | N/A |
| Required status checks | `Analyze & Test`; recommended: `Validate conventional title` | Only if CI is later enabled for `dev` PRs | None |
| Block force pushes | Yes | Yes | Recommended |
| Restrict deletions | Yes | Yes | Recommended |
| Bypass list | GitHub Actions app (for the release workflow); repository admins for emergencies | Repository admins if needed for maintenance | Repository admins optional |

### Notes and Caveats

- **Release workflow bypass on `main`:** the `release` job in `deploy.yml`
  pushes `chore(release): vX.Y.Z` commits and tags directly to `main` using the
  workflow's `GITHUB_TOKEN`. Add the **GitHub Actions** app to the `main`
  ruleset's bypass list, otherwise the release push is rejected. Keep
  `contents: write` limited to the release workflow.
- **Required checks on `dev`:** `deploy.yml` triggers only on PRs targeting
  `main`, pushes to `main`, and tags, although `PR Title Check` runs on every
  pull request. Requiring `Analyze & Test` on `dev` now would block PRs because
  that check would not run. Either rely on local checks and reviewer
  verification, or extend `deploy.yml` to run on `dev` PRs in a separate,
  reviewed change.
- **Docs-only PRs on `main`:** PR CI in `deploy.yml` ignores `docs/**` and
  root-level `*.md` changes, while `PR Title Check` still runs. If
  `Analyze & Test` is required on `main`, a docs-only PR may stay pending
  because that check is not reported; resolve this with a maintainer bypass for
  that PR or by adjusting workflow triggers separately. Changes under `.github/`
  are not ignored and do run CI.
- **Docs branch flexibility:** `docs` intentionally has no mandatory PR or
  check requirements. Quality is enforced through review of `docs` → `main` PRs
  and the `docs:` commit convention.
- **Tags:** branch rulesets do not protect tags. Optionally add a separate tag
  ruleset for `v*` that blocks updates and deletions while allowing the release
  workflow to create tags.
- **Repository merge settings:** allow merge commits and squash merging, and
  enable automatic deletion of head branches so short-lived topic branches are
  cleaned up.
