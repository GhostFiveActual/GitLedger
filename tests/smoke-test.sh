#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SCRIPT="$ROOT_DIR/gh-repo-lifecycle.sh"
TMP_DIR="$(mktemp -d)"

cleanup() {
  rm -rf "$TMP_DIR"
}

trap cleanup EXIT

mkdir -p "$TMP_DIR/bin"

cat > "$TMP_DIR/bin/gh" <<'EOF'
#!/usr/bin/env bash

if [[ "$1 $2" == "repo list" ]]; then
  cat <<JSON
[
  {
    "name": "active-repo",
    "nameWithOwner": "GhostFiveActual/active-repo",
    "isFork": false,
    "isArchived": false,
    "updatedAt": "2022-01-01T00:00:00Z",
    "visibility": "PUBLIC",
    "url": "https://github.com/GhostFiveActual/active-repo"
  },
  {
    "name": "fork-repo",
    "nameWithOwner": "GhostFiveActual/fork-repo",
    "isFork": true,
    "isArchived": false,
    "updatedAt": "2022-01-01T00:00:00Z",
    "visibility": "PUBLIC",
    "url": "https://github.com/GhostFiveActual/fork-repo"
  },
  {
    "name": "archived-repo",
    "nameWithOwner": "GhostFiveActual/archived-repo",
    "isFork": false,
    "isArchived": true,
    "updatedAt": "2021-01-01T00:00:00Z",
    "visibility": "PUBLIC",
    "url": "https://github.com/GhostFiveActual/archived-repo"
  }
]
JSON
  exit 0
fi

if [[ "$1 $2" == "repo archive" ]]; then
  echo "mock archive $3"
  exit 0
fi

if [[ "$1 $2" == "repo unarchive" ]]; then
  echo "mock unarchive $3"
  exit 0
fi

if [[ "$1 $2" == "repo delete" ]]; then
  echo "mock delete $3"
  exit 0
fi

echo "Unsupported mock gh command: $*" >&2
exit 1
EOF

chmod +x "$TMP_DIR/bin/gh"

export PATH="$TMP_DIR/bin:$PATH"

echo "Checking Bash syntax..."
bash -n "$SCRIPT"

echo "Testing help..."
"$SCRIPT" help >/dev/null

echo "Testing audit..."
"$SCRIPT" audit --visibility public > "$TMP_DIR/audit.txt"
grep -q "Total: 3" "$TMP_DIR/audit.txt"

echo "Testing list generation..."
"$SCRIPT" list --visibility public --file "$TMP_DIR/repos.txt" --no-forks --no-archived
grep -q "GhostFiveActual/active-repo" "$TMP_DIR/repos.txt"

if grep -q "fork-repo" "$TMP_DIR/repos.txt"; then
  echo "Fork filtering failed."
  exit 1
fi

if grep -q "archived-repo" "$TMP_DIR/repos.txt"; then
  echo "Archived filtering failed."
  exit 1
fi

echo "Testing CSV export..."
"$SCRIPT" export --visibility public --report "$TMP_DIR/report.csv"
grep -q "name,nameWithOwner,visibility" "$TMP_DIR/report.csv"
grep -q "active-repo" "$TMP_DIR/report.csv"

echo "Testing archive dry-run..."
"$SCRIPT" archive --file "$TMP_DIR/repos.txt" --dry-run > "$TMP_DIR/archive-dry-run.txt"
grep -q "DRY RUN" "$TMP_DIR/archive-dry-run.txt"

echo "Testing skip file..."
echo "GhostFiveActual/active-repo" > "$TMP_DIR/keep.txt"
"$SCRIPT" archive --file "$TMP_DIR/repos.txt" --skip-file "$TMP_DIR/keep.txt" --yes > "$TMP_DIR/archive-skip.txt"
grep -q "Skipping protected repository" "$TMP_DIR/archive-skip.txt"

echo "Testing delete dry-run..."
"$SCRIPT" delete --file "$TMP_DIR/repos.txt" --dry-run > "$TMP_DIR/delete-dry-run.txt"
grep -q "Would delete repository" "$TMP_DIR/delete-dry-run.txt"

echo "All smoke tests passed."