# Outputs - Vertex AI Workbench

output "instance_names" {
  description = "Noms des instances Workbench créées"
  value       = module.workbench.instance_names
}

output "jupyterlab_urls" {
  description = "URLs JupyterLab pour accéder aux instances"
  value       = module.workbench.jupyterlab_urls
}

output "instance_details" {
  description = "Détails complets des instances"
  value       = module.workbench.instance_details
}

output "console_urls" {
  description = "URLs de la console GCP pour gérer les instances"
  value       = module.workbench.instance_urls
}

output "looker_uri" {
  description = "URL de l'instance Looker, si elle est activée"
  value       = var.looker_enabled ? google_looker_instance.main[0].looker_uri : null
}

output "monitoring_dashboard_url" {
  description = "URL de la console Cloud Monitoring pour le cockpit, si activé"
  value = var.monitoring_enabled ? (
    "https://console.cloud.google.com/monitoring/dashboards/custom/${split("/", google_monitoring_dashboard.data_platform[0].id)[3]}?project=${var.project_id}"
  ) : null
}
