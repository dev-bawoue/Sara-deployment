resource "google_monitoring_dashboard" "data_platform" {
  count = var.monitoring_enabled ? 1 : 0

  project = var.project_id

  dashboard_json = jsonencode({
    displayName = "Data Platform - BigQuery & Looker"
    gridLayout = {
      columns = "2"
      widgets = [
        {
          text = {
            content = "## Data platform\nBigQuery workload and storage metrics. Manage Looker instance health and operations in the [Looker console](https://console.cloud.google.com/looker/instances?project=${var.project_id})."
            format  = "MARKDOWN"
          }
        },
        {
          title = "BigQuery queries per second"
          xyChart = {
            dataSets = [{
              plotType = "LINE"
              timeSeriesQuery = {
                timeSeriesFilter = {
                  filter = "metric.type=\"bigquery.googleapis.com/query/count\" AND resource.type=\"global\""
                  aggregation = {
                    alignmentPeriod  = "60s"
                    perSeriesAligner = "ALIGN_RATE"
                  }
                }
              }
            }]
            yAxis = {
              label = "queries / second"
              scale = "LINEAR"
            }
          }
        },
        {
          title = "BigQuery bytes scanned per second"
          xyChart = {
            dataSets = [{
              plotType = "LINE"
              timeSeriesQuery = {
                timeSeriesFilter = {
                  filter = "metric.type=\"bigquery.googleapis.com/query/scanned_bytes\" AND resource.type=\"global\""
                  aggregation = {
                    alignmentPeriod  = "60s"
                    perSeriesAligner = "ALIGN_RATE"
                  }
                }
                unitOverride = "By/s"
              }
            }]
            yAxis = {
              label = "bytes / second"
              scale = "LINEAR"
            }
          }
        },
        {
          title = "BigQuery stored bytes by dataset"
          xyChart = {
            dataSets = [{
              plotType = "LINE"
              timeSeriesQuery = {
                timeSeriesFilter = {
                  filter = "metric.type=\"bigquery.googleapis.com/storage/stored_bytes\" AND resource.type=\"bigquery_dataset\""
                  aggregation = {
                    alignmentPeriod  = "300s"
                    perSeriesAligner = "ALIGN_MEAN"
                  }
                }
                unitOverride = "By"
              }
            }]
            yAxis = {
              label = "bytes"
              scale = "LINEAR"
            }
          }
        },
        {
          title = "BigQuery jobs in flight"
          xyChart = {
            dataSets = [{
              plotType = "LINE"
              timeSeriesQuery = {
                timeSeriesFilter = {
                  filter = "metric.type=\"bigquery.googleapis.com/job/num_in_flight\" AND resource.type=\"bigquery_project\""
                  aggregation = {
                    alignmentPeriod  = "60s"
                    perSeriesAligner = "ALIGN_MEAN"
                  }
                }
                unitOverride = "1"
              }
            }]
            yAxis = {
              label = "jobs"
              scale = "LINEAR"
            }
          }
        }
      ]
    }
  })

  depends_on = [
    google_project_service.monitoring,
    google_project_service.bigquery,
  ]
}

resource "google_monitoring_alert_policy" "bigquery_in_flight_jobs" {
  count = var.monitoring_enabled ? 1 : 0

  project      = var.project_id
  display_name = "BigQuery jobs in flight above threshold"
  combiner     = "OR"
  enabled      = true

  conditions {
    display_name = "BigQuery in-flight jobs exceed configured threshold"

    condition_threshold {
      filter          = "resource.type=\"bigquery_project\" AND metric.type=\"bigquery.googleapis.com/job/num_in_flight\""
      duration        = "300s"
      comparison      = "COMPARISON_GT"
      threshold_value = var.bigquery_in_flight_jobs_threshold

      aggregations {
        alignment_period   = "60s"
        per_series_aligner = "ALIGN_MEAN"
      }
    }
  }

  notification_channels = var.monitoring_notification_channel_ids

  documentation {
    content   = "BigQuery in-flight jobs exceeded the configured threshold for five minutes. Review job queues and slot capacity in BigQuery."
    mime_type = "text/markdown"
  }

  depends_on = [
    google_project_service.monitoring,
    google_project_service.bigquery,
  ]
}
