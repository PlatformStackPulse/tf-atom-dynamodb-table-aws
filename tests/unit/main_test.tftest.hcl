# Unit Tests for tf-atom-dynamodb-table-aws
#
# These tests use a mock AWS provider — no real AWS calls are made (plan-only).
# Run with:         terraform test
# Run verbose:      terraform test -verbose
# Run specific:     terraform test -run "creates_when_enabled"

mock_provider "aws" {}

# tf-label labels + the module's own required inputs (hash_key, dynamodb_attributes).
variables {
  namespace = "eg"
  stage     = "test"
  name      = "thing"

  hash_key = "PK"
  dynamodb_attributes = [
    {
      name = "PK"
      type = "S"
    }
  ]
}

# ---------------------------------------------------------------------------
# Test: module creates the table when enabled (default)
# ---------------------------------------------------------------------------
run "creates_when_enabled" {
  command = plan

  assert {
    condition     = length(aws_dynamodb_table.this) == 1
    error_message = "Expected exactly one DynamoDB table to be planned when enabled."
  }

  assert {
    condition     = aws_dynamodb_table.this[0].hash_key == "PK"
    error_message = "Table hash_key should match the configured hash_key input."
  }

  assert {
    condition     = aws_dynamodb_table.this[0].billing_mode == "PAY_PER_REQUEST"
    error_message = "Default billing_mode should be PAY_PER_REQUEST."
  }
}

# ---------------------------------------------------------------------------
# Test: streams are disabled by default
# ---------------------------------------------------------------------------
run "streams_disabled_by_default" {
  command = plan

  assert {
    condition     = aws_dynamodb_table.this[0].stream_enabled == false
    error_message = "stream_enabled should default to false."
  }
}

# ---------------------------------------------------------------------------
# Test: streams can be enabled with a view type
# ---------------------------------------------------------------------------
run "streams_enabled_with_view_type" {
  command = plan

  variables {
    stream_enabled   = true
    stream_view_type = "NEW_AND_OLD_IMAGES"
  }

  assert {
    condition     = aws_dynamodb_table.this[0].stream_enabled == true
    error_message = "stream_enabled should be true when set."
  }

  assert {
    condition     = aws_dynamodb_table.this[0].stream_view_type == "NEW_AND_OLD_IMAGES"
    error_message = "stream_view_type should propagate to the resource."
  }
}

# ---------------------------------------------------------------------------
# Test: module creates nothing when disabled
# ---------------------------------------------------------------------------
run "disabled_creates_nothing" {
  command = plan

  variables {
    enabled = false
  }

  assert {
    condition     = length(aws_dynamodb_table.this) == 0
    error_message = "No DynamoDB table should be planned when enabled = false."
  }

  assert {
    condition     = output.arn == null
    error_message = "arn output should be null when the module is disabled."
  }

  assert {
    condition     = output.id == null
    error_message = "id output should be null when the module is disabled."
  }
}
