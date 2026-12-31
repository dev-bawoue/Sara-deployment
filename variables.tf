# Variables - Vertex AI Workbench

variable "project_id" {
  description = "ID du projet Google Cloud"
  type        = string
}

variable "region" {
  description = "Région GCP par défaut"
  type        = string
  default     = "europe-west1"
}

variable "default_zone" {
  description = "Zone GCP par défaut pour les instances Workbench"
  type        = string
  default     = "europe-west1-b"
}

variable "network_name" {
  description = "Nom du réseau VPC"
  type        = string
  default     = "default"
}

variable "subnet_name" {
  description = "Nom du sous-réseau"
  type        = string
  default     = "default"
}

variable "service_account_email" {
  description = "Email du service account (null = service account par défaut de Compute Engine)"
  type        = string
  default     = null
}

variable "notebook_instances" {
  description = "Map des instances Workbench à créer"
  type = map(object({
    zone                 = optional(string)
    machine_type         = optional(string)
    boot_disk_size_gb    = optional(number)
    data_disk_size_gb    = optional(number)
    disable_public_ip    = optional(bool)
    idle_timeout_seconds = optional(number)
    owner                = optional(string)
    labels               = optional(map(string))
  }))

  default = {
    "data-scientist-1" = {
      owner = "user@company.com"
    }
  }
}

variable "common_labels" {
  description = "Labels communs appliqués à toutes les instances"
  type        = map(string)
  default = {
    managed_by  = "terraform"
    environment = "dev"
  }
}

variable "looker_enabled" {
  description = "Créer une instance Looker (Google Cloud core)"
  type        = bool
  default     = false
}

variable "looker_name" {
  description = "Nom de l'instance Looker"
  type        = string
  default     = "data-platform-looker"
}

variable "looker_region" {
  description = "Région de l'instance Looker"
  type        = string
  default     = "europe-west1"
}

variable "looker_platform_edition" {
  description = "Édition Looker (vérifier les droits et le tarif avant déploiement)"
  type        = string
  default     = "LOOKER_CORE_STANDARD_ANNUAL"

  validation {
    condition = contains([
      "LOOKER_CORE_STANDARD_ANNUAL",
      "LOOKER_CORE_ENTERPRISE_ANNUAL",
      "LOOKER_CORE_EMBED_ANNUAL",
      "LOOKER_CORE_NONPROD_STANDARD_ANNUAL",
      "LOOKER_CORE_NONPROD_ENTERPRISE_ANNUAL",
      "LOOKER_CORE_NONPROD_EMBED_ANNUAL",
    ], var.looker_platform_edition)
    error_message = "Choisissez une édition Looker Core annuelle prise en charge."
  }
}

variable "looker_public_ip_enabled" {
  description = "Activer l'accès public à Looker; pour une instance privée, configurer PSC séparément"
  type        = bool
  default     = true
}

variable "looker_oauth_client_id" {
  description = "Client ID OAuth requis pour Looker quand looker_enabled est true"
  type        = string
  default     = ""
}

variable "looker_oauth_client_secret" {
  description = "Secret OAuth requis pour Looker; fournir via TF_VAR_looker_oauth_client_secret"
  type        = string
  sensitive   = true
  default     = ""
}

variable "looker_allowed_email_domains" {
  description = "Domaines autorisés dans les paramètres d'administration Looker (liste vide = non configuré)"
  type        = list(string)
  default     = []
}

variable "monitoring_enabled" {
  description = "Créer le tableau de bord Cloud Monitoring et l'alerte BigQuery"
  type        = bool
  default     = false
}

variable "bigquery_in_flight_jobs_threshold" {
  description = "Seuil de jobs BigQuery simultanés déclenchant une alerte"
  type        = number
  default     = 100

  validation {
    condition     = var.bigquery_in_flight_jobs_threshold > 0
    error_message = "Le seuil de jobs BigQuery doit être supérieur à zéro."
  }
}

variable "monitoring_notification_channel_ids" {
  description = "IDs des canaux de notification Cloud Monitoring préexistants"
  type        = list(string)
  default     = []
}
