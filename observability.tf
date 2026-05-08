resource "aws_sns_topic" "capture_processing_alerts" {
  name = "photo-dex-capture-processing-alerts"
}

resource "aws_sns_topic_subscription" "capture_processing_alerts_email" {
  count = var.observability_alarm_email == "" ? 0 : 1

  topic_arn = aws_sns_topic.capture_processing_alerts.arn
  protocol  = "email"
  endpoint  = var.observability_alarm_email
}

resource "aws_cloudwatch_metric_alarm" "capture_processing_failures" {
  alarm_name          = "photo-dex-capture-processing-failures"
  alarm_description   = "Alerts when Photo-Dex capture processing emits a failure metric."
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = 1
  datapoints_to_alarm = 1
  threshold           = 1
  period              = 300
  statistic           = "Sum"
  namespace           = "PhotoDex/CaptureProcessing"
  metric_name         = "CaptureProcessingFailureCount"
  treat_missing_data  = "notBreaching"

  alarm_actions = [aws_sns_topic.capture_processing_alerts.arn]
}

resource "aws_cloudwatch_metric_alarm" "capture_rejection_demo_trigger" {
  alarm_name          = "photo-dex-capture-rejection-demo-trigger"
  alarm_description   = "Alerts when a user rejects a processed capture so the observability demo is easy to reproduce."
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = 1
  datapoints_to_alarm = 1
  threshold           = 1
  period              = 300
  statistic           = "Sum"
  namespace           = "PhotoDex/CaptureDecisions"
  metric_name         = "RejectedCaptureCount"
  treat_missing_data  = "notBreaching"

  alarm_actions = [aws_sns_topic.capture_processing_alerts.arn]
}
