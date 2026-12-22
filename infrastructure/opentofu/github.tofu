resource "github_repository" "template" {
  name        = "template"
  description = "The base template that every repository in my OpenTofu stack starts from"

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

  lifecycle {
    ignore_changes = [
      security_and_analysis,
    ]
  }

  archived           = false
  archive_on_destroy = true
}

locals {
  github_forks = {
    "autoconsent" = {
      source_owner = "duckduckgo"
      source_repo  = "autoconsent"
      description  = ""
      topics       = []
    }
  }
}

data "github_repository" "fork_source" {
  for_each = local.github_forks

  full_name = "${each.value.source_owner}/${each.value.source_repo}"
}

#trivy:ignore:GIT-0001
resource "github_repository" "fork" {
  for_each = local.github_forks

  name         = each.key
  fork         = true
  visibility   = "public"
  source_owner = each.value.source_owner
  source_repo  = each.value.source_repo
  description  = each.value.description
  topics       = lookup(each.value, "topics", null)

  lifecycle {
    precondition {
      condition     = data.github_repository.fork_source[each.key].visibility == "public"
      error_message = "Choose a public source for ${each.key}. GitHub forks inherit the visibility of their source."
    }
  }

  archived           = lookup(each.value, "archived", false)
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
      description = "Temporary pipeline: builds DuckDuckGo's autoconsent extension and signs it as an unlisted AMO add-on for Zen Browser"
      topics = [
        "autoconsent",
        "browser-extension",
        "firefox-addon",
        "zen-browser",
      ]
    }
    "barskov.dev" = {
      description  = "My personal website and blog, built with Hugo and served from Cloudflare R2"
      homepage_url = "https://barskov.dev"
      topics = [
        "blog",
        "hugo",
        "personal-website",
        "cloudflare-r2",
        "opentofu",
      ]
    }
    "cv" = {
      description = "My CV as one Markdown file, built into a PDF with pandoc and Tectonic"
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
      description = "My personal infrastructure as code: GitHub, GitLab, Cloudflare, and Spacelift in OpenTofu, plus CI images"
      visibility  = "public"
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
      description = "Symlink-based dotfiles for macOS and Linux: zsh, git, and mise, with a one-command bootstrap"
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
      description = "My personal knowledge base, kept as Logseq graphs"
      topics = [
        "notes",
        "knowledge-base",
        "logseq",
      ]
    }
    "poolside" = {
      description = "Native swim workout planner for macOS and iOS. Create, edit and export structured pool swims to Apple Watch using WorkoutKit, with conversational AI coaching planned."
      visibility  = "private"
      topics = [
        "swift",
        "swiftui",
        "macos",
        "ios",
        "apple-watch",
        "workoutkit",
        "swimming",
        "swim-training",
        "workout-planner",
        "structured-workouts",
        "fitness",
        "interval-training",
        "apple-ecosystem",
        "offline-first",
      ]
    }
    "pytest-table-driven-tests" = {
      description = "Table-driven tests with pytest, shown on a small FastAPI URL shortener"
      visibility  = "public"
      topics = [
        "python",
        "pytest",
        "table-driven-tests",
        "testing",
        "fastapi",
      ]
    }
    "python-grpc-testing-demo" = {
      description = "How to unit-test a bidirectional streaming gRPC client in Python with grpcio-testing"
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
      description = "A collection of Docker Compose recipes"
      visibility  = "public"
      topics = [
        "docker",
        "compose",
        "docker-compose",
        "recipes",
      ]
    }
    "skills" = {
      description = "Small, focused agent skills for Claude Code, Codex, and OpenCode: one job each, no ceremony"
      visibility  = "public"
      topics = [
        "agent-skills",
        "claude-code",
        "codex",
        "opencode",
        "llms",
      ]
    }
    "stars-keeper" = {
      description = "A Go CLI that tracks and categorizes GitHub stars, so the one you need is easy to find"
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
      description = "A CLI to manage stacked pull requests"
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

resource "github_repository_vulnerability_alerts" "main" {
  for_each = {
    for name, repository in merge(
      { template = github_repository.template },
      github_repository.fork,
      github_repository.main,
    ) : name => repository.name if !repository.archived
  }

  repository = each.value
  enabled    = true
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
