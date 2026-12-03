mock_provider "aws" {
  override_during = plan

  mock_resource "aws_db_instance" {
    defaults = {
      master_user_secret = [{
        kms_key_id    = "arn:aws:kms:ap-northeast-2:123456789012:key/00000000-0000-0000-0000-000000000000"
        secret_arn    = "arn:aws:secretsmanager:ap-northeast-2:123456789012:secret:rds-mock"
        secret_status = "active"
      }]
    }
  }

  mock_data "aws_availability_zones" {
    defaults = {
      names = ["ap-northeast-2a", "ap-northeast-2c"]
    }
  }

  mock_data "aws_caller_identity" {
    defaults = {
      account_id = "123456789012"
    }
  }

  mock_data "aws_iam_policy_document" {
    defaults = {
      json = jsonencode({
        Version   = "2012-10-17"
        Statement = []
      })
    }
  }
}

variables {
  github_oidc_subject        = "repo:owner@123/repository@456:environment:production"
  failure_notification_email = "alerts@example.com"
}

run "failure_notifications_use_the_configured_email" {
  command = plan

  override_resource {
    target          = aws_sns_topic.task_failure
    override_during = plan
    values = {
      arn = "arn:aws:sns:ap-northeast-2:123456789012:autotrader-prod-task-failure"
    }
  }

  assert {
    condition = (
      aws_sns_topic_subscription.task_failure_email.protocol == "email"
      && aws_sns_topic_subscription.task_failure_email.topic_arn == aws_sns_topic.task_failure.arn
      && aws_sns_topic_subscription.task_failure_email.endpoint == var.failure_notification_email
    )
    error_message = "The email subscription must reference the failure notification topic and the configured email address."
  }
}
