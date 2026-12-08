resource "google_iam_workload_identity_pool" "github" {
  project                   = "rubin-automation-prod"
  workload_identity_pool_id = "github-actions"
  display_name              = "GitHub Actions"
}

resource "google_iam_workload_identity_pool_provider" "idf_deploy" {
  project                            = "rubin-automation-prod"
  workload_identity_pool_id          = google_iam_workload_identity_pool.github.workload_identity_pool_id
  workload_identity_pool_provider_id = "idf-deploy"
  display_name                       = "idf_deploy"

  attribute_mapping = {
    "google.subject"                = "assertion.sub"
    "attribute.repository_id"       = "assertion.repository_id"
    "attribute.repository_owner_id" = "assertion.repository_owner_id"
  }

  attribute_condition = <<-EOT
    assertion.repository_owner_id == '${local.idf_deploy_repository_owner_id}' &&
    assertion.repository_id == '${local.idf_deploy_repository_id}' &&
    assertion.event_name in ['push', 'pull_request', 'schedule', 'workflow_dispatch']
  EOT

  oidc {
    issuer_uri = "https://token.actions.githubusercontent.com"
  }
}
