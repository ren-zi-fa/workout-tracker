#!/usr/bin/env node
// Generates the next semantic version and a categorized changelog from
// conventional commits since the last tag.
//
// The changelog groups commits by category (never linking to individual
// commits) and ignores `docs` commits entirely.
//
// Usage:
//   node release.mjs            # compute + print JSON to stdout (preview)
//   node release.mjs --write    # also prepend the new section to CHANGELOG.md
//
// Output JSON: { version, hasChanges, bump, changelog }
import { execSync } from 'node:child_process';
import { readFileSync, writeFileSync } from 'node:fs';

// Category mapping: conventional commit type -> { section label, bump }.
// `docs` is intentionally omitted so it never appears in the changelog.
const CATEGORIES = {
  feat: { label: 'Features', bump: 'minor' },
  fix: { label: 'Bug Fixes', bump: 'patch' },
  perf: { label: 'Performance', bump: 'patch' },
  refactor: { label: 'Code Improvements', bump: 'patch' },
};

// Deterministic order of sections in the changelog.
const SECTION_ORDER = [
  'Features',
  'Bug Fixes',
  'Performance',
  'Code Improvements',
  'Breaking Changes',
];

const BUMP_RANK = { patch: 1, minor: 2, major: 3 };

function run(cmd) {
  try {
    return execSync(cmd, {
      encoding: 'utf8',
      stdio: ['pipe', 'pipe', 'ignore'],
    }).trim();
  } catch {
    return '';
  }
}

function getLastTag() {
  // Exclude pre-release tags (e.g. v2.6.0-beta.1) so they never become the
  // baseline for the next stable release; otherwise a merged beta branch would
  // leave no conventional commits "since" the last tag and the release would
  // be silently skipped.
  return run('git describe --tags --abbrev=0 --match "v*" --exclude "*-beta.*"');
}

function parseVersion(tag) {
  const match = /^v?(\d+)\.(\d+)\.(\d+)/.exec(tag || '');
  if (!match) return [0, 0, 0];
  return [Number(match[1]), Number(match[2]), Number(match[3])];
}

function getCommits(lastTag) {
  const range = lastTag ? `${lastTag}..HEAD` : 'HEAD';
  // Record separator \x1e between commits, unit separator \x1f between fields.
  const raw = run(
    `git log ${range} --pretty=format:%H%x1f%s%x1f%b%x1e`,
  );
  if (!raw) return [];
  return raw
    .split('\x1e')
    .filter(Boolean)
    .map((record) => {
      const [hash, subject, body] = record.split('\x1f');
      return { hash, subject: subject || '', body: body || '' };
    })
    .reverse(); // oldest first, so the changelog reads chronologically
}

// Parses a conventional commit subject: `type(scope)!: description`.
function parseSubject(subject) {
  const match = /^([A-Za-z]+)(\([^)]*\))?(!)?:\s*(.*)$/.exec(subject.trim());
  if (!match) return null;
  return {
    type: match[1].toLowerCase(),
    breaking: Boolean(match[3]),
    description: (match[4] || '').trim(),
  };
}

function hasBreakingBody(body) {
  return /^BREAKING[ -]CHANGE:/m.test(body);
}

function higherBump(a, b) {
  if (!a) return b;
  if (!b) return a;
  return BUMP_RANK[a] >= BUMP_RANK[b] ? a : b;
}

function buildChangelog(version, entries) {
  const date = new Date().toISOString().slice(0, 10);
  const lines = [`## [${version}] - ${date}`, ''];
  for (const label of SECTION_ORDER) {
    const items = entries[label] || [];
    if (!items.length) continue;
    lines.push(`### ${label}`, '');
    for (const item of items) lines.push(`- ${item}`);
    lines.push('');
  }
  return `${lines.join('\n').trimEnd()}\n`;
}

function main() {
  const lastTag = getLastTag();
  const commits = getCommits(lastTag);
  const [major, minor, patch] = parseVersion(lastTag);

  const entries = {};
  for (const label of SECTION_ORDER) entries[label] = [];

  let bump = null;

  for (const commit of commits) {
    const parsed = parseSubject(commit.subject);
    if (!parsed) continue;
    if (parsed.type === 'docs') continue;

    const breaking = parsed.breaking || hasBreakingBody(commit.body);
    const description = parsed.description || commit.subject.trim();

    if (breaking) {
      entries['Breaking Changes'].push(description);
      bump = higherBump(bump, 'major');
    } else if (CATEGORIES[parsed.type]) {
      entries[CATEGORIES[parsed.type].label].push(description);
      bump = higherBump(bump, CATEGORIES[parsed.type].bump);
    }
    // Unknown types (e.g. `ci`, `chore`, `style`, `test`) are ignored.
  }

  if (!bump) {
    return { version: null, hasChanges: false, bump: null, changelog: '' };
  }

  let [nextMajor, nextMinor, nextPatch] = [major, minor, patch];
  if (bump === 'major') {
    nextMajor += 1;
    nextMinor = 0;
    nextPatch = 0;
  } else if (bump === 'minor') {
    nextMinor += 1;
    nextPatch = 0;
  } else {
    nextPatch += 1;
  }

  const version = `${nextMajor}.${nextMinor}.${nextPatch}`;
  const changelog = buildChangelog(version, entries);

  return { version, hasChanges: true, bump, changelog };
}

// Prepend the new section right after the `# Changelog` header.
function updateChangelogFile(section) {
  const file = 'CHANGELOG.md';
  const header = '# Changelog\n\n';
  let existing = '';
  try {
    existing = readFileSync(file, 'utf8');
  } catch {
    existing = header;
  }

  let rest = existing;
  if (rest.startsWith('# Changelog')) {
    const separator = rest.indexOf('\n\n');
    if (separator !== -1) rest = rest.slice(separator + 2);
  }

  writeFileSync(file, `${header}${section}${rest}`);
}

const result = main();
if (process.argv.includes('--write') && result.hasChanges) {
  updateChangelogFile(result.changelog);
}
console.log(JSON.stringify(result));
