resource "github_repository" "template" {
  name        = "template"
  description = "A base template repository for all my repositories"

  visibility = "public"

  auto_init   = true
  is_template = true

  has_issues   = false
  has_projects = false
  has_wiki     = false

  allow_auto_merge   = true
  allow_merge_commit = false
  allow_squash_merge = false
  allow_rebase_merge = true

  delete_branch_on_merge = true

  topics = ["template"]

  vulnerability_alerts = true

  lifecycle {
    ignore_changes = [
      security_and_analysis,
    ]
  }

  archived           = false
  archive_on_destroy = true
}

locals {
  github_repository_default = {
    archived               = false
    description            = ""
    homepage_url           = ""
    has_issues             = false
    has_discussions        = false
    has_projects           = false
    has_wiki               = false
    allow_merge_commit     = false
    allow_squash_merge     = false
    allow_rebase_merge     = true
    allow_auto_merge       = true
    delete_branch_on_merge = true
    topics                 = []
    required_status_checks = []
    visibility             = "private"
    collaborators          = []
    actions_secrets        = {}
  }
  github_repositories = {
    "autoconsent-build" = {
      description = "A temporary repository for Vibe-Coded version of the release pipeline for Autoconsent Extension"
      topics = [
        "autoconsent",
        "browser-extension",
        "firefox-addon",
        "zen-browser",
      ]
    }
    "barskov.dev" = {
      topics = [
        "blog",
        "hugo",
        "personal-website",
        "cloudflare-r2",
        "opentofu",
      ]
    }
    "cv" = {
      description = "Sources for my resume"
      visibility  = "public"
      topics = [
        "cv",
        "curriculum-vitae",
        "resume",
        "markdown",
        "pandoc",
      ]
    }
    "dev" = {
      visibility = "public"
      topics = [
        "infrastructure",
        "infrastructure-as-code",
        "opentofu",
        "github",
        "gitlab",
        "cloudflare",
        "spacelift",
      ]
    }
    "dotfiles" = {
      description = "My dev machine configuration via ansible."
      visibility  = "public"
      topics = [
        "dotfiles",
        "dotfiles-macos",
        "dotfiles-linux",
        "shell",
        "zsh",
      ]
    }
    "notes" = {
      topics = [
        "notes",
        "knowledge-base",
        "logseq",
      ]
    }
    "pytest-table-driven-tests" = {
      visibility = "public"
      topics = [
        "python",
        "pytest",
        "table-driven-tests",
        "testing",
        "fastapi",
      ]
    }
    "python-grpc-testing-demo" = {
      description = "A simple demo for `grpc-testing` package"
      visibility  = "public"
      topics = [
        "grpc",
        "python",
        "grpcio-testing",
        "testing",
        "unit-testing",
      ]
    }
    "recipes" = {
      description = "A collection of usefule recipes for Compose"
      visibility  = "public"
      topics = [
        "docker",
        "compose",
        "docker-compose",
        "recipes",
      ]
    }
    "skills" = {
      visibility = "public"
      topics = [
        "agent-skills",
        "claude-code",
        "codex",
        "opencode",
        "llms",
      ]
    }
    "stars-keeper" = {
      description = "I use it to keep track of my starred repositories and to categorize them"
      visibility  = "public"
      topics = [
        "github",
        "github-stars",
        "stars",
        "go",
        "cli",
      ]
    }

    # Archived
    "experience" = {
      topics = [
        "knowledge",
        "learning",
        "notes",
        "wiki",
        "nextra",
      ]
      required_status_checks = [
        "Vercel",
      ]
      archived = true
    }
    "keycloak-terraform-demo" = {
      visibility = "public"
      archived   = true
    }
    "meetup-2026-03-27" = {
      visibility = "public"
      archived   = true
    }
    "prompts" = {
      description = "Prompts I am using with Zed AI assistant"
      visibility  = "public"
      topics = [
        "zed",
        "prompt-engineering",
        "llms",
      ]
      archived = true
    }
    "sandbox-volur" = {
      archived = true
    }
    "spr-ctl" = {
      collaborators = [
        {
          username   = "artemnorin"
          permission = "push"
        },
        {
          username   = "art4noir"
          permission = "push"
        },
      ]
      archived = true
    }
  }
}

#trivy:ignore:GIT-0001
resource "github_repository" "main" {
  for_each = {
    for name, config in local.github_repositories : name => merge(local.github_repository_default, config)
  }

  name         = each.key
  description  = each.value.description
  homepage_url = each.value.homepage_url

  visibility = each.value.visibility

  auto_init = true

  has_issues   = each.value.has_issues
  has_projects = each.value.has_projects
  has_wiki     = each.value.has_wiki

  allow_auto_merge   = each.value.allow_auto_merge
  allow_merge_commit = each.value.allow_merge_commit
  allow_squash_merge = each.value.allow_squash_merge
  allow_rebase_merge = each.value.allow_rebase_merge

  delete_branch_on_merge = each.value.delete_branch_on_merge

  topics = each.value.topics

  vulnerability_alerts = true

  lifecycle {
    ignore_changes = [
      security_and_analysis,
      # GitHub applies a template only when it creates a repository.
      template,
    ]
  }

  template {
    owner      = local.github_owner
    repository = github_repository.template.name
  }

  archived           = each.value.archived
  archive_on_destroy = true
}

resource "github_branch_default" "main" {
  for_each = {
    for name, config in local.github_repositories : name => merge(local.github_repository_default, config)
  }
  repository = github_repository.main[each.key].name
  branch     = "main"
}

resource "github_branch_protection" "main" {
  for_each = {
    for name, config in local.github_repositories : name => merge(local.github_repository_default, config)
  }

  repository_id = github_repository.main[each.key].node_id

  pattern                = "main"
  require_signed_commits = true

  required_status_checks {
    strict   = false
    contexts = each.value.required_status_checks
  }
}

resource "github_repository_collaborators" "main" {
  for_each = {
    for name, config in local.github_repositories : name => merge(local.github_repository_default, config)
    if length(lookup(merge(local.github_repository_default, config), "collaborators", [])) > 0
  }

  repository = github_repository.main[each.key].name

  dynamic "user" {
    for_each = each.value.collaborators
    content {
      username   = user.value.username
      permission = user.value.permission
    }
  }
}

resource "github_actions_secret" "barskov_dev_s3_access_key_id" {
  repository      = github_repository.main["barskov.dev"].name
  secret_name     = "RCLONE_S3_ACCESS_KEY_ID"
  plaintext_value = cloudflare_api_token.github_actions_barskov_dev.id
}

resource "github_actions_secret" "barskov_dev_s3_secret_access_key" {
  repository      = github_repository.main["barskov.dev"].name
  secret_name     = "RCLONE_S3_SECRET_ACCESS_KEY"
  plaintext_value = sha256(cloudflare_api_token.github_actions_barskov_dev.value)
}
