#!/usr/bin/env bats

# TDD RED: Infrastructure file contracts for gha-repo-index
# These tests define the required file structure before any implementation exists.

setup() {
  REPO_ROOT="$(cd "$BATS_TEST_DIRNAME/../.." && pwd)"
}

# --- Action definition ---

@test "action.yaml exists" {
  [ -f "$REPO_ROOT/action.yaml" ]
}

@test "action.yaml has name field" {
  grep -q '^name:' "$REPO_ROOT/action.yaml"
}

@test "action.yaml has description field" {
  grep -q '^description:' "$REPO_ROOT/action.yaml"
}

@test "action.yaml has branding icon field" {
  grep -q 'icon:' "$REPO_ROOT/action.yaml"
}

@test "action.yaml has branding color field" {
  grep -q 'color:' "$REPO_ROOT/action.yaml"
}

@test "action.yaml has OWNER input" {
  grep -q 'OWNER:' "$REPO_ROOT/action.yaml"
}

@test "action.yaml has REPOS input" {
  grep -q 'REPOS:' "$REPO_ROOT/action.yaml"
}

@test "action.yaml has AI_ENABLED input" {
  grep -q 'AI_ENABLED:' "$REPO_ROOT/action.yaml"
}

@test "action.yaml has OUTPUT_DIR input" {
  grep -q 'OUTPUT_DIR:' "$REPO_ROOT/action.yaml"
}

@test "action.yaml uses composite runs" {
  grep -q 'using:.*composite' "$REPO_ROOT/action.yaml"
}

# --- Scripts ---

@test "scripts/common.sh exists and is executable" {
  [ -x "$REPO_ROOT/scripts/common.sh" ]
}

@test "scripts/collect-repo-metadata.sh exists and is executable" {
  [ -x "$REPO_ROOT/scripts/collect-repo-metadata.sh" ]
}

@test "scripts/render.sh exists and is executable" {
  [ -x "$REPO_ROOT/scripts/render.sh" ]
}

@test "scripts/generate-registry.sh exists and is executable" {
  [ -x "$REPO_ROOT/scripts/generate-registry.sh" ]
}

@test "scripts/summarize-with-ai.sh exists and is executable" {
  [ -x "$REPO_ROOT/scripts/summarize-with-ai.sh" ]
}

# --- CI & cleanup ---

@test "no tag-deleting cleanup script (the reusables never delete tags, qte77/.github#23)" {
  [ ! -e "$REPO_ROOT/.github/scripts/delete_branch_pr_tag.sh" ]
}

@test "release workflows call the qte77/.github reusables" {
  grep -qE 'uses: qte77/\.github/\.github/workflows/bump-version\.yml@[0-9a-f]{40}' "$REPO_ROOT/.github/workflows/bump-version.yml"
  grep -qE 'uses: qte77/\.github/\.github/workflows/tag-release\.yml@[0-9a-f]{40}' "$REPO_ROOT/.github/workflows/tag-release.yml"
  grep -qE 'uses: qte77/\.github/\.github/workflows/publish-release\.yml@[0-9a-f]{40}' "$REPO_ROOT/.github/workflows/tag-release.yml"
  grep -qE 'uses: qte77/\.github/\.github/workflows/publish-release\.yml@[0-9a-f]{40}' "$REPO_ROOT/.github/workflows/publish-release.yml"
}

@test "floating major tag moves only for the highest release tag, after the vX.Y.Z guard" {
  # One vX.Y.Z guard in tag-release.yml's move job; two in publish-release.yml (validate
  # and move job), so a deleted move-job guard is caught even though validate's stays.
  [ "$(grep -cF '[[ "$TAG" =~ ^v[0-9]+' "$REPO_ROOT/.github/workflows/tag-release.yml")" -eq 1 ]
  [ "$(grep -cF '[[ "$TAG" =~ ^v[0-9]+' "$REPO_ROOT/.github/workflows/publish-release.yml")" -eq 2 ]
  for f in tag-release.yml publish-release.yml; do
    wf="$REPO_ROOT/.github/workflows/$f"
    [ -f "$wf" ]
    guard=$(grep -nF '[[ "$TAG" =~ ^v[0-9]+' "$wf" | tail -1 | cut -d: -f1)
    major=$(grep -nF 'MAJOR="${TAG%%.*}"' "$wf" | cut -d: -f1)
    highest=$(grep -nF 'if [ "$TAG" != "$HIGHEST" ]; then' "$wf" | cut -d: -f1)
    sha=$(grep -nF 'commits/$TAG' "$wf" | cut -d: -f1)
    [ -n "$guard" ]
    [ -n "$major" ]
    [ -n "$highest" ]
    [ -n "$sha" ]
    [ "$guard" -lt "$major" ]
    [ "$major" -lt "$highest" ]
    [ "$highest" -lt "$sha" ]
  done
}

@test ".github/workflows/test.yml exists" {
  [ -f "$REPO_ROOT/.github/workflows/test.yml" ]
}

# --- Project config ---

@test "pyproject.toml exists" {
  [ -f "$REPO_ROOT/pyproject.toml" ]
}

@test "pyproject.toml has bumpversion config" {
  grep -q 'tool.bumpversion' "$REPO_ROOT/pyproject.toml"
}

@test "Makefile exists" {
  [ -f "$REPO_ROOT/Makefile" ]
}

@test "Makefile has test target" {
  grep -q '^test:' "$REPO_ROOT/Makefile" || grep -q '^test ' "$REPO_ROOT/Makefile"
}

@test "Makefile has lint target" {
  grep -q '^lint:' "$REPO_ROOT/Makefile" || grep -q '^lint ' "$REPO_ROOT/Makefile"
}

@test "Makefile has setup_dev target" {
  grep -q '^setup_dev:' "$REPO_ROOT/Makefile" || grep -q '^setup_dev ' "$REPO_ROOT/Makefile"
}

# --- Documentation ---

@test "README.md exists" {
  [ -f "$REPO_ROOT/README.md" ]
}

@test "docs/ecosystem.md exists" {
  [ -f "$REPO_ROOT/docs/ecosystem.md" ]
}

@test "LICENSE exists" {
  [ -f "$REPO_ROOT/LICENSE" ]
}

# --- Test infrastructure ---

@test "tests/test_helper/gh_mock.bash exists" {
  [ -f "$REPO_ROOT/tests/test_helper/gh_mock.bash" ]
}

@test "tests/fixtures/repo_list.json exists" {
  [ -f "$REPO_ROOT/tests/fixtures/repo_list.json" ]
}

@test "tests/fixtures/repo_contents.json exists" {
  [ -f "$REPO_ROOT/tests/fixtures/repo_contents.json" ]
}

@test "tests/fixtures/readme_base64.txt exists" {
  [ -f "$REPO_ROOT/tests/fixtures/readme_base64.txt" ]
}
