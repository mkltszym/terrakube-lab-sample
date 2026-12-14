terraform {
  required_version = ">= 1.5"

  cloud {
    hostname     = "terrakube-api.localhost"
    organization = "lab"

    workspaces {
      name = "terrakube-lab-github"
    }
  }

  required_providers {
    random = { source = "hashicorp/random", version = "~> 3.6" }
    time   = { source = "hashicorp/time", version = "~> 0.12" }
    null   = { source = "hashicorp/null", version = "~> 3.2" }
  }
}
