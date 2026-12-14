terraform {
  required_version = ">= 1.5"

  # CLI-driven runs from a workstation: terraform login terrakube-api.localhost, then
  # terraform plan/apply. VCS-driven runs ignore this block (the executor injects its own backend).
  cloud {
    hostname     = "terrakube-api.localhost"
    organization = "lab"

    workspaces {
      name = "lab-network"
    }
  }

  required_providers {
    random = { source = "hashicorp/random", version = "~> 3.6" }
    time   = { source = "hashicorp/time", version = "~> 0.12" }
  }
}
