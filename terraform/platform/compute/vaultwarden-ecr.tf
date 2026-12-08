################################################################################
# ECR repository for the Vaultwarden image (javaBin/vaultwarden-image).
#
# Not the ecr-repo module: its lifecycle expires every tagged image older than
# other_expire_days, which would delete the image a running service pulls
# from. Here tags are immutable, every release is tagged v<version>, and only
# count-based retention applies to tagged images. Deploys pin the digest.
################################################################################

resource "aws_ecr_repository" "vaultwarden" {
  name                 = "${var.project}-vaultwarden"
  image_tag_mutability = "IMMUTABLE"

  image_scanning_configuration {
    scan_on_push = true
  }

  encryption_configuration {
    encryption_type = "AES256"
  }

  tags = {
    Name = "${var.project}-vaultwarden"
  }

  lifecycle {
    prevent_destroy = true
  }
}

resource "aws_ecr_lifecycle_policy" "vaultwarden" {
  repository = aws_ecr_repository.vaultwarden.name

  policy = jsonencode({
    rules = [
      {
        rulePriority = 1
        description  = "Expire untagged images after 1 day"
        selection = {
          tagStatus   = "untagged"
          countType   = "sinceImagePushed"
          countUnit   = "days"
          countNumber = 1
        }
        action = { type = "expire" }
      },
      {
        rulePriority = 2
        description  = "Keep the last 10 release tags (rollback targets); no age-based expiry"
        selection = {
          tagStatus     = "tagged"
          tagPrefixList = ["v"]
          countType     = "imageCountMoreThan"
          countNumber   = 10
        }
        action = { type = "expire" }
      }
    ]
  })
}
