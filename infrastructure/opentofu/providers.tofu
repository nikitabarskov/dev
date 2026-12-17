locals {
  github_owner = "nikitabarskov"
}

provider "cloudflare" {}
provider "github" {
  owner = local.github_owner
  token = var.github_oauth_token
}
provider "gitlab" {
  token = var.gitlab_oauth_token
}
provider "spacelift" {}
provider "random" {}
provider "onepassword" {}
