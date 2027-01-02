# Create SNS Topic
resource "aws_sns_topic" "notifications" {
  name = "My-first-sns-topic"

  tags = {
    Name        = "SNS-Notification"
    Environment = "Dev"
  }
}

# Email Subscription
resource "aws_sns_topic_subscription" "email" {
  topic_arn = aws_sns_topic.notifications.arn
  protocol  = "email"
  endpoint  = var.email_address
}

# SMS Subscription
resource "aws_sns_topic_subscription" "sms" {
  topic_arn = aws_sns_topic.notifications.arn
  protocol  = "sms"
  endpoint  = var.phone_number
}
