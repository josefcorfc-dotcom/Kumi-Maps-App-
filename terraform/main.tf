terraform {
  required_version = ">= 1.3.0"
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 5.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.0"
    }
  }
}

provider "google" {
  project = "neurobin-project" # Reemplaza con tu Project ID de GCP
  region  = "us-central1"
}

data "google_project" "project" {}

resource "random_id" "suffix" {
  byte_length = 4
}

# =====================================================================
# PLANO PI_3: CRIPTOGRAFÍA & SEGURIDAD (Cloud KMS)
# =====================================================================
resource "google_kms_key_ring" "neurobin_keyring" {
  name     = "neurobin-keyring-${random_id.suffix.hex}"
  location = "us-central1"
}

resource "google_kms_crypto_key" "aleph_crypto_key" {
  name     = "aleph-crypto-key-${random_id.suffix.hex}"
  key_ring = google_kms_key_ring.neurobin_keyring.id
}

# Permisos IAM para que Pub/Sub use la llave KMS
resource "google_kms_crypto_key_iam_member" "pubsub_kms" {
  crypto_key_id = google_kms_crypto_key.aleph_crypto_key.id
  role          = "roles/cloudkms.cryptoKeyEncrypterDecrypter"
  member        = "serviceAccount:service-${data.google_project.project.number}@gcp-sa-pubsub.iam.gserviceaccount.com"
}

# Permisos IAM para que Vertex AI use la llave KMS
resource "google_kms_crypto_key_iam_member" "vertex_kms" {
  crypto_key_id = google_kms_crypto_key.aleph_crypto_key.id
  role          = "roles/cloudkms.cryptoKeyEncrypterDecrypter"
  member        = "serviceAccount:service-${data.google_project.project.number}@gcp-sa-aiplatform.iam.gserviceaccount.com"
}

# Permisos IAM para que Dataflow (workers de Compute Engine) use la llave KMS
resource "google_kms_crypto_key_iam_member" "compute_kms" {
  crypto_key_id = google_kms_crypto_key.aleph_crypto_key.id
  role          = "roles/cloudkms.cryptoKeyEncrypterDecrypter"
  member        = "serviceAccount:${data.google_project.project.number}-compute@developer.gserviceaccount.com"
}

# =====================================================================
# PLANO PI_1: SENSORIAL / INGESTA (Pub/Sub & Storage)
# =====================================================================
resource "google_storage_bucket" "neurobin_bucket" {
  name                        = "neurobin-assets-${random_id.suffix.hex}"
  location                    = "US-CENTRAL1"
  uniform_bucket_level_access = true
  force_destroy               = true
}

resource "google_pubsub_topic" "sensorial_topic" {
  name         = "neurobin-sensorial-ingest"
  kms_key_name = google_kms_crypto_key.aleph_crypto_key.id
  depends_on = [
    google_kms_crypto_key_iam_member.pubsub_kms
  ]
}

resource "google_pubsub_subscription" "sensorial_sub" {
  name  = "neurobin-sensorial-subscription"
  topic = google_pubsub_topic.sensorial_topic.id
}

# Orquestación de datos asíncronos en tiempo real mediante Dataflow
resource "google_dataflow_job" "dataflow_stream_pipeline" {
  name              = "neurobin-stream-pipeline"
  template_gcs_path = "gs://dataflow-templates-us-central1/latest/Pubsub_To_Gcs_Text"
  temp_gcs_location = "gs://${google_storage_bucket.neurobin_bucket.name}/temp"
  
  parameters = {
    inputTopic           = google_pubsub_topic.sensorial_topic.id
    outputDirectory      = "gs://${google_storage_bucket.neurobin_bucket.name}/output/"
    outputFilenamePrefix = "neurobin-telemetry"
  }

  depends_on = [
    google_kms_crypto_key_iam_member.compute_kms
  ]
}

# =====================================================================
# PLANO PI_2: ESPACIO LATENTE / IA (Vertex AI Matching Engine)
# =====================================================================
resource "google_vertex_ai_index" "neurobin_latent_index" {
  display_name        = "neurobin-latent-index"
  description         = "Vector space matching for NeuroBIN high-dimensional states R^8 to R^4"
  region              = "us-central1"
  index_update_method = "STREAM_UPDATE" # Permite inserciones en tiempo real sin reiniciar el index

  metadata {
    config {
      dimensions            = 8
      distance_measure_type = "COSINE_DISTANCE"
      algorithm_config {
        brute_force_config {} # Usamos búsqueda exacta para preservar el rigor topológico
      }
    }
  }

  encryption_spec {
    kms_key_name = google_kms_crypto_key.aleph_crypto_key.id
  }

  depends_on = [
    google_kms_crypto_key_iam_member.vertex_kms
  ]
}

resource "google_vertex_ai_index_endpoint" "neurobin_index_endpoint" {
  display_name            = "neurobin-latent-endpoint"
  description             = "Endpoint hosting NeuroBIN topological index"
  region                  = "us-central1"
  public_endpoint_enabled = true

  encryption_spec {
    kms_key_name = google_kms_crypto_key.aleph_crypto_key.id
  }

  depends_on = [
    google_kms_crypto_key_iam_member.vertex_kms
  ]
}

# =====================================================================
# PLANO PI_4: EJECUCIÓN / ACCIÓN (Cloud Run v2)
# =====================================================================
resource "google_cloud_run_v2_service" "action_engine" {
  name                = "neurobin-action-engine"
  location            = "us-central1"
  deletion_protection = false

  template {
    containers {
      image = "us-docker.pkg.dev/cloudrun/container/hello" # Contenedor demo, sustituir con tu imagen con Three.js
      env {
        name  = "PUBSUB_TOPIC"
        value = google_pubsub_topic.sensorial_topic.id
      }
      env {
        name  = "VERTEX_INDEX_ENDPOINT"
        value = google_vertex_ai_index_endpoint.neurobin_index_endpoint.public_endpoint_domain_name
      }
      env {
        name  = "SYSTEM_RANK"
        value = "Maximum (4)"
      }
      env {
        name  = "CANTOR_BIJECTION"
        value = "infinity - n = NeuroBIN"
      }
    }
  }
}
