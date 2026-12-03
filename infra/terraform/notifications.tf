# 예약 작업 실패 알림에 사용할 SNS topic
resource "aws_sns_topic" "task_failure" {
  name = "${local.name_prefix}-task-failure"
}

resource "aws_sns_topic_subscription" "task_failure_email" {
  topic_arn = aws_sns_topic.task_failure.arn
  protocol  = "email"
  endpoint  = var.failure_notification_email
}
