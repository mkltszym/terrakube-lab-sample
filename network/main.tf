# Producer module: creates a few values and exposes them as root-module outputs.
# The `app` module reads these outputs from this workspace's state.

variable "pet_length" {
  type    = number
  default = 2
}

resource "random_pet" "this" {
  length = var.pet_length
}

resource "time_static" "created" {}

output "name" {
  description = "Random name shared with the app module"
  value       = random_pet.this.id
}

output "created_at" {
  value = time_static.created.rfc3339
}
