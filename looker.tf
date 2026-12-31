resource "google_looker_instance" "main" {
  count = var.looker_enabled ? 1 : 0

  project           = var.project_id
  name              = var.looker_name
  region            = var.looker_region
  platform_edition  = var.looker_platform_edition
  public_ip_enabled = var.looker_public_ip_enabled

  oauth_config {
    client_id     = var.looker_oauth_client_id
    client_secret = var.looker_oauth_client_secret
  }

  dynamic "admin_settings" {
    for_each = length(var.looker_allowed_email_domains) > 0 ? [1] : []
    content {
      allowed_email_domains = var.looker_allowed_email_domains
    }
  }

  lifecycle {
    precondition {
      condition = (
        !var.looker_enabled ||
        (var.looker_oauth_client_id != "" && var.looker_oauth_client_secret != "")
      )
      error_message = "Set the Looker OAuth client ID and secret before enabling Looker."
    }
  }

  depends_on = [google_project_service.looker]
}
