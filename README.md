# Plateforme Data Google Cloud - Terraform

Infrastructure as Code pour déployer des instances **Vertex AI Workbench**, une instance **Looker (Google Cloud core)** et un cockpit d'observabilité **Cloud Monitoring** pour BigQuery.

## Composants

- **Vertex AI Workbench** : instances JupyterLab configurables, Shielded VM, IP publique désactivée par défaut et arrêt après inactivité.
- **Looker (Google Cloud core)** : instance facultative, avec édition, région, OAuth et domaines de connexion configurables.
- **Cockpit Cloud Monitoring** : tableau de bord BigQuery (requêtes, octets scannés, stockage et jobs en cours) et alerte configurable sur le nombre de jobs simultanés.

## 🚀 Démarrage rapide

### Prérequis

- [Terraform](https://www.terraform.io/downloads) >= 1.2
- Compte Google Cloud Platform avec un projet actif
- APIs Compute Engine et Notebooks. Les APIs Looker, Monitoring et BigQuery sont activées automatiquement lorsque les composants correspondants sont sélectionnés.
- Droits IAM pour créer les ressources configurées et activer des APIs.

### Installation

1. **Clonez ce repository** :
```bash
git clone https://github.com/dev-bawoue/Sara-deployment.git
cd Sara-deployment
```

2. **Configurez vos variables** :
```bash
cp terraform.tfvars.example terraform.tfvars
# Renseignez project_id et ajustez les composants dans terraform.tfvars
```

3. **Activez Looker si nécessaire** :
```bash
export TF_VAR_looker_oauth_client_id="..."
export TF_VAR_looker_oauth_client_secret="..."
```

Définissez `looker_enabled = true` dans `terraform.tfvars`. Les identifiants OAuth doivent provenir de la configuration OAuth Looker prévue pour votre projet; ne les écrivez pas dans un fichier versionné. Le secret sera néanmoins présent dans l'état Terraform : utilisez un backend distant sécurisé avec contrôle d'accès et chiffrement.

4. **Planifiez et déployez** :
```bash
terraform init
terraform plan
terraform apply
```

### Cockpit de monitoring

Définissez `monitoring_enabled = true` pour créer le tableau de bord Cloud Monitoring et l'alerte BigQuery. Le seuil d'alerte par défaut est de 100 jobs simultanés pendant cinq minutes; adaptez `bigquery_in_flight_jobs_threshold` à la charge réelle. Pour recevoir des notifications, créez d'abord un canal de notification Cloud Monitoring puis indiquez son ID dans `monitoring_notification_channel_ids`. Sans canal, les incidents restent consultables dans Cloud Monitoring.

Les sorties donnent les URLs JupyterLab, Looker et du tableau de bord après application.

## Looker et coûts

Les instances Looker Core nécessitent une édition et un contrat éligibles et entraînent des coûts de licence. Vérifiez la disponibilité régionale, les tarifs, les quotas et les exigences OAuth avant d'activer `looker_enabled`. L'adresse IP publique est activée par défaut pour rendre le démarrage accessible; pour une production privée, configurez Private Service Connect et les contrôles réseau adaptés avant de désactiver l'accès public.

## Vertex AI Workbench

Pour accéder à JupyterLab :
```bash
terraform output jupyterlab_urls
```

Les composants Looker et monitoring sont désactivés par défaut pour préserver les déploiements Workbench existants. Activez-les explicitement dans `terraform.tfvars`.

## Documentation

- [Vertex AI Workbench](https://cloud.google.com/vertex-ai/docs/workbench)
- [Looker (Google Cloud core)](https://cloud.google.com/looker/docs/looker-core-instance-setup)
- [Cloud Monitoring dashboards](https://cloud.google.com/monitoring/dashboards)
- [Cloud Monitoring alerting](https://cloud.google.com/monitoring/alerts)
- [Terraform Google Provider](https://registry.terraform.io/providers/hashicorp/google/latest/docs)
- [google_workbench_instance](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/workbench_instance)
- [google_looker_instance](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/looker_instance)
