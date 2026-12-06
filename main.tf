resource "random_pet" "project_name" {
  length = 2
}

resource "random_password" "app_password" {
  length  = 12
  special = false
}

resource "local_file" "hello" {
  filename = "output/${var.environment}/hello.txt"
  content  = "Welcom to ${random_pet.project_name.id}"
}

resource "local_file" "settings" {
  filename = "output/${var.environment}/settings.json"
  content = jsonencode({
    project     = random_pet.project_name.id
    environment = var.environment
    owner       = var.project_owner
    port        = var.app_port
  })
}

resource "local_sensitive_file" "secret" {
  filename        = "output/${var.environment}/secret.txt"
  content         = random_password.app_password.result
  file_permission = "0600"
}

resource "kubernetes_namespace_v1" "app_ns" {
  metadata {
    name = "${var.environment}-${random_pet.project_name.id}"
  }
}

resource "kubernetes_config_map_v1" "app_config" {
  metadata {
    name      = "app-config"
    namespace = kubernetes_namespace_v1.app_ns.metadata[0].name
  }

  data = {
    environment = var.environment
    owner       = var.project_owner
    port        = tostring(var.app_port)
  }
}