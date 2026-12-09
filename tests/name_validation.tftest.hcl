# Validation tests for the `name` input.
#
# Run offline with `tofu test` (or `terraform test`): the AWS provider is mocked,
# so no credentials or AWS account are needed.

mock_provider "aws" {
  mock_data "aws_ecr_lifecycle_policy_document" {
    defaults = {
      json = "{\"rules\":[]}"
    }
  }

  mock_data "aws_iam_policy_document" {
    defaults = {
      json = "{\"Version\":\"2012-10-17\",\"Statement\":[]}"
    }
  }
}

##############################
# Names accepted by ECR
##############################

run "accepts_simple_name" {
  command = plan

  variables {
    name = "app"
  }

  assert {
    condition     = aws_ecr_repository.this.name == "app"
    error_message = "Expected the repository to be named 'app'."
  }
}

run "accepts_namespaced_name" {
  command = plan

  variables {
    name = "app-name/php"
  }

  assert {
    condition     = aws_ecr_repository.this.name == "app-name/php"
    error_message = "Expected the repository to be named 'app-name/php'."
  }
}

run "accepts_name_with_periods" {
  command = plan

  variables {
    name = "team/my.app_v2"
  }

  assert {
    condition     = aws_ecr_repository.this.name == "team/my.app_v2"
    error_message = "Expected the repository to be named 'team/my.app_v2'."
  }
}

run "accepts_two_characters" {
  command = plan

  variables {
    name = "ab"
  }

  assert {
    condition     = aws_ecr_repository.this.name == "ab"
    error_message = "Expected the repository to be named 'ab'."
  }
}

##############################
# Names rejected by ECR
##############################

run "rejects_empty_name" {
  command = plan

  variables {
    name = ""
  }

  expect_failures = [var.name]
}

run "rejects_single_character" {
  command = plan

  variables {
    name = "a"
  }

  expect_failures = [var.name]
}

run "rejects_too_long_name" {
  command = plan

  variables {
    name = join("", [for i in range(257) : "a"])
  }

  expect_failures = [var.name]
}

run "rejects_uppercase" {
  command = plan

  variables {
    name = "MyApp"
  }

  expect_failures = [var.name]
}

run "rejects_whitespace" {
  command = plan

  variables {
    name = "my app"
  }

  expect_failures = [var.name]
}

run "rejects_leading_separator" {
  command = plan

  variables {
    name = "-app"
  }

  expect_failures = [var.name]
}

run "rejects_trailing_separator" {
  command = plan

  variables {
    name = "app_"
  }

  expect_failures = [var.name]
}

run "rejects_consecutive_separators" {
  command = plan

  variables {
    name = "my--app"
  }

  expect_failures = [var.name]
}

run "rejects_leading_slash" {
  command = plan

  variables {
    name = "/app"
  }

  expect_failures = [var.name]
}

run "rejects_trailing_slash" {
  command = plan

  variables {
    name = "app/"
  }

  expect_failures = [var.name]
}

run "rejects_empty_path_segment" {
  command = plan

  variables {
    name = "team//app"
  }

  expect_failures = [var.name]
}
