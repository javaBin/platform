################################################################################
# ECR repository for the Vaultwarden image (javaBin/vaultwarden-image).
#
# Not the ecr-repo module: its lifecycle expires every tagged image older than
# other_expire_days, which would delete the image a running service pulls
# from. Here tagged images never expire: a service pins a digest, and expiring
# an old release could break a task restart that still uses it. Storage cost
# is small; old releases are removed by hand once no service uses them.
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
        description  = "Expire untagged images after 1 day (tagged images never expire)"
        selection = {
          tagStatus   = "untagged"
          countType   = "sinceImagePushed"
          countUnit   = "days"
          countNumber = 1
        }
        action = { type = "expire" }
      },
    ]
  })
}
