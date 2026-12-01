# Trends that the alarms in alarms.tf do not show: storage growth, load and traffic.
# Error counts that are normally zero stay with the alarms only.
locals {
  dashboard_region = "ap-northeast-1"
  rds_dimensions   = ["DBInstanceIdentifier", aws_db_instance.main.identifier]
  app_dimensions   = ["FunctionName", aws_lambda_function.app.function_name]
  y_axis_from_zero = { left = { min = 0 } }
}

resource "aws_cloudwatch_dashboard" "main" {
  dashboard_name = "${var.app_name}-${var.environment}"

  dashboard_body = jsonencode({
    start = "-P7D"
    widgets = [
      {
        type = "metric", x = 0, y = 0, width = 4, height = 6
        properties = {
          title   = "RDS free storage"
          region  = local.dashboard_region
          view    = "gauge"
          period  = 300
          stat    = "Minimum"
          metrics = [concat(["AWS/RDS", "FreeStorageSpace"], local.rds_dimensions)]
          yAxis   = { left = { min = 0, max = var.db_allocated_storage * 1024 * 1024 * 1024 } }
        }
      },
      {
        type = "metric", x = 4, y = 0, width = 5, height = 6
        properties = {
          title  = "RDS storage"
          region = local.dashboard_region
          view   = "timeSeries"
          yAxis  = local.y_axis_from_zero
          period = 300
          metrics = [
            concat(["AWS/RDS", "FreeStorageSpace"], local.rds_dimensions, [{ stat = "Minimum", label = "Free" }]),
            concat(["AWS/RDS", "TransactionLogsDiskUsage"], local.rds_dimensions, [{ stat = "Maximum", label = "WAL" }]),
          ]
        }
      },
      {
        type = "metric", x = 9, y = 0, width = 5, height = 6
        properties = {
          title       = "RDS connections"
          region      = local.dashboard_region
          view        = "timeSeries"
          yAxis       = local.y_axis_from_zero
          period      = 300
          stat        = "Maximum"
          metrics     = [concat(["AWS/RDS", "DatabaseConnections"], local.rds_dimensions)]
          annotations = { horizontal = [{ label = "Alarm", value = 80 }] }
        }
      },
      {
        type = "metric", x = 14, y = 0, width = 5, height = 6
        properties = {
          title   = "RDS CPU"
          region  = local.dashboard_region
          view    = "timeSeries"
          yAxis   = local.y_axis_from_zero
          period  = 300
          stat    = "Maximum"
          metrics = [concat(["AWS/RDS", "CPUUtilization"], local.rds_dimensions)]
        }
      },
      {
        type = "metric", x = 19, y = 0, width = 5, height = 6
        properties = {
          title   = "RDS freeable memory"
          region  = local.dashboard_region
          view    = "timeSeries"
          yAxis   = local.y_axis_from_zero
          period  = 300
          stat    = "Minimum"
          metrics = [concat(["AWS/RDS", "FreeableMemory"], local.rds_dimensions)]
        }
      },
      {
        type = "metric", x = 0, y = 6, width = 8, height = 6
        properties = {
          title  = "App invocations"
          region = local.dashboard_region
          view   = "timeSeries"
          yAxis  = local.y_axis_from_zero
          period = 300
          stat   = "Sum"
          metrics = [
            concat(["AWS/Lambda", "Invocations"], local.app_dimensions),
            concat(["AWS/Lambda", "Errors"], local.app_dimensions),
          ]
        }
      },
      {
        type = "metric", x = 8, y = 6, width = 8, height = 6
        properties = {
          title  = "App duration"
          region = local.dashboard_region
          view   = "timeSeries"
          yAxis  = local.y_axis_from_zero
          period = 300
          metrics = [
            concat(["AWS/Lambda", "Duration"], local.app_dimensions, [{ stat = "p95", label = "p95" }]),
            concat(["AWS/Lambda", "Duration"], local.app_dimensions, [{ stat = "Average", label = "Average" }]),
          ]
        }
      },
      {
        type = "metric", x = 16, y = 6, width = 8, height = 6
        properties = {
          title       = "App concurrency"
          region      = local.dashboard_region
          view        = "timeSeries"
          yAxis       = local.y_axis_from_zero
          period      = 300
          stat        = "Maximum"
          metrics     = [concat(["AWS/Lambda", "ConcurrentExecutions"], local.app_dimensions)]
          annotations = { horizontal = [{ label = "Reserved", value = var.app_reserved_concurrency }] }
        }
      },
      # S3 publishes storage metrics once a day.
      {
        type = "metric", x = 0, y = 12, width = 12, height = 6
        properties = {
          title     = "Mapshots bucket size"
          region    = local.dashboard_region
          view      = "singleValue"
          sparkline = true
          period    = 86400
          stat      = "Average"
          metrics   = [["AWS/S3", "BucketSizeBytes", "BucketName", aws_s3_bucket.mapshots.bucket, "StorageType", "StandardStorage"]]
        }
      },
      {
        type = "metric", x = 12, y = 12, width = 12, height = 6
        properties = {
          title     = "Mapshots object count"
          region    = local.dashboard_region
          view      = "singleValue"
          sparkline = true
          period    = 86400
          stat      = "Average"
          metrics   = [["AWS/S3", "NumberOfObjects", "BucketName", aws_s3_bucket.mapshots.bucket, "StorageType", "AllStorageTypes"]]
        }
      },
      # CloudFront publishes its metrics in us-east-1.
      {
        type = "metric", x = 0, y = 18, width = 8, height = 6
        properties = {
          title  = "CloudFront requests"
          region = "us-east-1"
          view   = "timeSeries"
          yAxis  = local.y_axis_from_zero
          period = 300
          stat   = "Sum"
          metrics = [
            ["AWS/CloudFront", "Requests", "DistributionId", aws_cloudfront_distribution.app.id, "Region", "Global", { label = "app" }],
            ["AWS/CloudFront", "Requests", "DistributionId", aws_cloudfront_distribution.mapshots.id, "Region", "Global", { label = "mapshots" }],
          ]
        }
      },
      {
        type = "metric", x = 8, y = 18, width = 8, height = 6
        properties = {
          title  = "CloudFront bytes downloaded"
          region = "us-east-1"
          view   = "timeSeries"
          yAxis  = local.y_axis_from_zero
          period = 300
          stat   = "Sum"
          metrics = [
            ["AWS/CloudFront", "BytesDownloaded", "DistributionId", aws_cloudfront_distribution.app.id, "Region", "Global", { label = "app" }],
            ["AWS/CloudFront", "BytesDownloaded", "DistributionId", aws_cloudfront_distribution.mapshots.id, "Region", "Global", { label = "mapshots" }],
          ]
        }
      },
      {
        type = "metric", x = 16, y = 18, width = 8, height = 6
        properties = {
          title  = "CloudFront 5xx error rate"
          region = "us-east-1"
          view   = "timeSeries"
          yAxis  = local.y_axis_from_zero
          period = 300
          stat   = "Average"
          metrics = [
            ["AWS/CloudFront", "5xxErrorRate", "DistributionId", aws_cloudfront_distribution.app.id, "Region", "Global", { label = "app" }],
            ["AWS/CloudFront", "5xxErrorRate", "DistributionId", aws_cloudfront_distribution.mapshots.id, "Region", "Global", { label = "mapshots" }],
          ]
        }
      },
    ]
  })
}
