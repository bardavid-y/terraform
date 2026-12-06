variable "environment" {
  description = "Create the dev ENV"
  type        = string
  default     = "dev"
}

variable "project_owner" {
  description = "Who owns this projects"
  type        = string
  default     = "Yossi"
}

variable "app_port" {
  description = " Port number for app config.file "
  type        = number
  default     = 3000
}