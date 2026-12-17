data "cloudflare_user" "me" {}

data "cloudflare_api_token_permission_groups_list" "user" {
  scope = urlencode("com.cloudflare.api.user")
}

data "cloudflare_api_token_permission_groups_list" "account" {
  scope = urlencode("com.cloudflare.api.account")
}

data "cloudflare_api_token_permission_groups_list" "zone" {
  scope = urlencode("com.cloudflare.api.account.zone")
}

data "cloudflare_api_token_permission_groups_list" "r2" {
  scope = urlencode("com.cloudflare.edge.r2.bucket")
}

locals {
  cloudflare_account_id = "a71133601c96b473ef65e3c9ea99d689"
  cloudflare_api_token_permission_groups = {
    user = {
      for permission_group in data.cloudflare_api_token_permission_groups_list.user.result :
      permission_group.name => permission_group
    }
    account = {
      for permission_group in data.cloudflare_api_token_permission_groups_list.account.result :
      permission_group.name => permission_group
    }
    zone = {
      for permission_group in data.cloudflare_api_token_permission_groups_list.zone.result :
      permission_group.name => permission_group
    }
    r2 = {
      for permission_group in data.cloudflare_api_token_permission_groups_list.r2.result :
      permission_group.name => permission_group
    }
  }
}

# Policies and permission groups follow the order the Cloudflare API returns.
# Provider v5.30+ compares them by position, so another order plans an update
# that resets the token value in state.
resource "cloudflare_api_token" "barskov_dev" {
  name = "spacelift-barskov-dev"
  policies = [
    {
      effect = "allow"
      permission_groups = [
        { id = local.cloudflare_api_token_permission_groups.account["Workers R2 Storage Read"].id },
        { id = local.cloudflare_api_token_permission_groups.account["Workers R2 Storage Write"].id },
      ]
      resources = jsonencode({
        "com.cloudflare.api.account.${local.cloudflare_account_id}" = "*"
      })
    },
    {
      effect = "allow"
      permission_groups = [
        { id = local.cloudflare_api_token_permission_groups.zone["Zone Transform Rules Write"].id },
        { id = local.cloudflare_api_token_permission_groups.zone["Zone Transform Rules Read"].id },
        { id = local.cloudflare_api_token_permission_groups.zone["Zone Settings Write"].id },
        { id = local.cloudflare_api_token_permission_groups.zone["DNS Write"].id },
        { id = local.cloudflare_api_token_permission_groups.zone["Zone Settings Read"].id },
        { id = local.cloudflare_api_token_permission_groups.zone["DNS Read"].id },
        { id = local.cloudflare_api_token_permission_groups.zone["Zone Write"].id },
      ]
      resources = jsonencode({
        "com.cloudflare.api.account.zone.*" = "*"
      })
    },
  ]
  status = "active"
}

resource "cloudflare_api_token" "github_actions_barskov_dev" {
  name = "github-actions-barskov-dev"
  policies = [{
    effect = "allow"
    permission_groups = [
      { id = local.cloudflare_api_token_permission_groups.r2["Workers R2 Storage Bucket Item Write"].id },
      { id = local.cloudflare_api_token_permission_groups.r2["Workers R2 Storage Bucket Item Read"].id },
    ]
    resources = jsonencode({
      "com.cloudflare.edge.r2.bucket.*" = "*"
    })
  }]
  status = "active"
}

resource "cloudflare_api_token" "spacelift" {
  name = "spacelift-nikitabarskov-dev"
  policies = [
    {
      effect = "allow"
      permission_groups = [
        { id = local.cloudflare_api_token_permission_groups.account["Account API Tokens Write"].id },
        { id = local.cloudflare_api_token_permission_groups.account["Transform Rules Read"].id },
        { id = local.cloudflare_api_token_permission_groups.account["Transform Rules Write"].id },
        { id = local.cloudflare_api_token_permission_groups.account["Account Settings Read"].id },
        { id = local.cloudflare_api_token_permission_groups.account["Account API Tokens Read"].id },
      ]
      resources = jsonencode({
        "com.cloudflare.api.account.${local.cloudflare_account_id}" = "*"
      })
    },
    {
      effect = "allow"
      permission_groups = [
        { id = local.cloudflare_api_token_permission_groups.account["Account API Tokens Write"].id },
        { id = local.cloudflare_api_token_permission_groups.account["Account Settings Read"].id },
        { id = local.cloudflare_api_token_permission_groups.account["Account API Tokens Read"].id },
      ]
      resources = jsonencode({
        "com.cloudflare.api.account.${local.cloudflare_account_id}" = "*"
      })
    },
    {
      effect = "allow"
      permission_groups = [
        { id = local.cloudflare_api_token_permission_groups.zone["Zone Settings Write"].id },
        { id = local.cloudflare_api_token_permission_groups.zone["DNS Write"].id },
        { id = local.cloudflare_api_token_permission_groups.zone["Zone Settings Read"].id },
        { id = local.cloudflare_api_token_permission_groups.zone["DNS Read"].id },
        { id = local.cloudflare_api_token_permission_groups.zone["Zone Read"].id },
        { id = local.cloudflare_api_token_permission_groups.zone["Zone Write"].id },
      ]
      resources = jsonencode({
        "com.cloudflare.api.account.zone.*" = "*"
      })
    },
    {
      effect = "allow"
      permission_groups = [
        { id = local.cloudflare_api_token_permission_groups.user["API Tokens Read"].id },
        { id = local.cloudflare_api_token_permission_groups.user["API Tokens Write"].id },
        { id = local.cloudflare_api_token_permission_groups.user["User Details Read"].id },
      ]
      resources = jsonencode({
        "com.cloudflare.api.user.${data.cloudflare_user.me.id}" = "*"
      })
    },
  ]
  status = "active"
}
