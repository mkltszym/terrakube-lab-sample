# Consumer module: reads the outputs of the `network` workspace.
# Requires "State shared" to be enabled in the network workspace settings.
data "terraform_remote_state" "network" {
  backend = "remote"
  config = {
    hostname     = "terrakube-api.localhost"
    organization = "lab"
    workspaces = {
      name = "lab-network"
    }
  }
}

locals {
  network_name = data.terraform_remote_state.network.outputs.name
}

resource "null_resource" "hello" {
  triggers = { network_name = local.network_name }
  provisioner "local-exec" {
    command = "echo 'app deployed on network ${local.network_name}'"
  }
}

output "message" {
  value = "app deployed on network ${local.network_name}"
}

# Reusable module from the Terrakube private registry (registry entry lab/petname, published from modules/pet, tag pet-v1.0.0).
module "pet" {
  source  = "terrakube-reg.localhost/lab/petname/random"
  version = "1.0.0"
  prefix  = "app"
}

output "pet_name" {
  value = module.pet.name
}
