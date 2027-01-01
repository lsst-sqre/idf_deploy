# PPDB Cloud Run Deploy Service Account

resource "google_service_account" "cloudrun_deploy" {
  account_id   = "cloudrun-deploy"
  display_name = "Terraform-managed service account to deploy Cloud Run functions"
  project      = local.project_id
}

resource "google_project_iam_member" "cloudrun_deploy_functions_developer" {
  role    = "roles/cloudfunctions.developer"
  member  = "serviceAccount:${google_service_account.cloudrun_deploy.email}"
  project = local.project_id
}

resource "google_project_iam_member" "cloudrun_deploy_run_developer" {
  role    = "roles/run.developer"
  member  = "serviceAccount:${google_service_account.cloudrun_deploy.email}"
  project = local.project_id
}

# Deploying a function or job requires permission to act as the service accounts
# that build and run it. Add the service accounts of any new ones here.
resource "google_service_account_iam_member" "cloudrun_deploy_service_account_user" {
  for_each = {
    cloudrun_build                    = google_service_account.cloudrun_build.name
    cloudrun_export_diasource_min_ssp = google_service_account.cloudrun_export_diasource_min_ssp.name
    cloudrun_load_sso                 = google_service_account.cloudrun_load_sso.name
    cloudrun_promote_chunks           = google_service_account.cloudrun_promote_chunks.name
    cloudrun_stage_chunk              = google_service_account.cloudrun_stage_chunk.name
  }

  service_account_id = each.value
  role               = "roles/iam.serviceAccountUser"
  member             = "serviceAccount:${google_service_account.cloudrun_deploy.email}"
}

resource "google_project_iam_member" "cloudrun_deploy_builds_editor" {
  role    = "roles/cloudbuild.builds.editor"
  member  = "serviceAccount:${google_service_account.cloudrun_deploy.email}"
  project = local.project_id
}

resource "google_project_iam_member" "cloudrun_deploy_artifact_registry_writer" {
  role    = "roles/artifactregistry.writer"
  member  = "serviceAccount:${google_service_account.cloudrun_deploy.email}"
  project = local.project_id
}

resource "google_project_iam_member" "cloudrun_deploy_storage_admin" {
  role    = "roles/storage.admin"
  member  = "serviceAccount:${google_service_account.cloudrun_deploy.email}"
  project = local.project_id
}

resource "google_project_iam_member" "cloudrun_deploy_storage_object_admin" {
  role    = "roles/storage.objectAdmin"
  member  = "serviceAccount:${google_service_account.cloudrun_deploy.email}"
  project = local.project_id
}

resource "google_service_account_iam_member" "cloudrun_deploy_service_account_token_creator" {
  service_account_id = google_service_account.cloudrun_deploy.name
  role               = "roles/iam.serviceAccountTokenCreator"
  member             = "serviceAccount:${google_service_account.cloudrun_deploy.email}"
}
