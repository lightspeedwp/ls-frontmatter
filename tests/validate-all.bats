#!/usr/bin/env bats

load helpers/common

setup() {
  setup_temp_dir
}

teardown() {
  teardown_temp_dir
}

@test "should validate a valid frontmatter file" {
  { cat scripts/__tests__/fixtures/valid-agent.yaml; echo '---'; } > "$TEST_TMPDIR/agent.yaml"
  run run_validation "$TEST_TMPDIR/agent.yaml"
  [ "$status" -eq 0 ]
}

@test "should detect invalid agent version" {
  create_test_file "invalid.yaml" "---
file_type: agent
name: Test Agent
description: Test agent description
tools: [read, grep]
version: invalid
---"
  run run_validation "$TEST_TMPDIR/invalid.yaml"
  [ "$status" -ne 0 ]
}

@test "should detect invalid date format" {
  create_test_file "bad-date.yaml" "---
file_type: agent
name: Test Agent
description: Test agent description
tools: [read, grep]
created_date: 01/15/2026
---"
  run run_validation "$TEST_TMPDIR/bad-date.yaml"
  [ "$status" -ne 0 ]
}

@test "should detect uppercase status" {
  create_test_file "upper-status.yaml" "---
file_type: agent
name: Test Agent
description: Test agent description
tools: [read, grep]
status: ACTIVE
---"
  run run_validation "$TEST_TMPDIR/upper-status.yaml"
  [ "$status" -ne 0 ]
}

@test "should detect too many tags" {
  create_test_file "too-many-tags.yaml" "---
file_type: agent
name: Test Agent
description: Test agent description
tools: [read, grep]
tags: [a, b, c, d, e, f, g, h, i, j]
---"
  run run_validation "$TEST_TMPDIR/too-many-tags.yaml"
  [ "$status" -ne 0 ]
}

@test "should validate date is ISO 8601 format" {
  create_test_file "valid-date.yaml" "---
file_type: agent
name: Test Agent
description: Test agent description
tools: [read, grep]
created_date: 2026-10-30
---"
  run run_validation "$TEST_TMPDIR/valid-date.yaml"
  [ "$status" -eq 0 ]
}

@test "should validate semantic version" {
  create_test_file "valid-version.yaml" "---
file_type: agent
name: Test Agent
description: Test agent description
tools: [read, grep]
version: v1.0.0
---"
  run run_validation "$TEST_TMPDIR/valid-version.yaml"
  [ "$status" -eq 0 ]
}

@test "should validate without v prefix" {
  create_test_file "version-no-v.yaml" "---
file_type: agent
name: Test Agent
description: Test agent description
tools: [read, grep]
version: 1.2.3
---"
  run run_validation "$TEST_TMPDIR/version-no-v.yaml"
  [ "$status" -eq 0 ]
}
