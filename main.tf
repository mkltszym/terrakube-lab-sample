# No-op change: a comment does not alter the plan (tests the approval gate with nothing to apply).
variable "greeting" {
  type    = string
  default = "hello from a terrakube pull request"
}

variable "pet_count" {
  type    = number
  default = 1
}

resource "random_pet" "this" {
  count  = var.pet_count
  length = 2
}

resource "time_static" "created" {}

resource "null_resource" "hello" {
  triggers = { greeting = var.greeting }
  provisioner "local-exec" {
    command = "echo '${var.greeting}'"
  }
}

resource "local_file" "note" {
  filename = "${path.module}/note.txt"
  content  = "${var.greeting} @ ${time_static.created.rfc3339}\n"
}

output "pets" {
  value = random_pet.this[*].id
}

output "created_at" {
  value = time_static.created.rfc3339
}
