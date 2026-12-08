################################################################################
# javabin-ci-vaultwarden-image — builds and pushes the Vaultwarden image
#
# Used by the workflow in javaBin/vaultwarden-image (main branch only). Can push
# to the javabin-vaultwarden ECR repository and nothing else.
################################################################################

resource "aws_iam_role" "ci_vaultwarden_image" {
  name = "${var.project}-ci-vaultwarden-image"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = {
        Federated = data.aws_iam_openid_connect_provider.github.arn
      }
      Action = "sts:AssumeRoleWithWebIdentity"
      Condition = {
        StringEquals = {
          "token.actions.githubusercontent.com:aud" = "sts.amazonaws.com"
          "token.actions.githubusercontent.com:sub" = "repo:${var.github_org}/vaultwarden-image:ref:refs/heads/main"
        }
      }
    }]
  })

  tags = {
    Name = "${var.project}-ci-vaultwarden-image"
    team = "shared"
  }
}

resource "aws_iam_role_policy" "ci_vaultwarden_image" {
  name = "push-vaultwarden-image"
  role = aws_iam_role.ci_vaultwarden_image.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        # GetAuthorizationToken takes no resource ARN; AWS requires "*" here.
        Sid      = "EcrLogin"
        Effect   = "Allow"
        Action   = "ecr:GetAuthorizationToken"
        Resource = "*"
      },
      {
        Sid    = "PushVaultwarden"
        Effect = "Allow"
        Action = [
          "ecr:BatchCheckLayerAvailability",
          "ecr:InitiateLayerUpload",
          "ecr:UploadLayerPart",
          "ecr:CompleteLayerUpload",
          "ecr:PutImage",
          "ecr:BatchGetImage",
          "ecr:DescribeImages",
        ]
        Resource = "arn:aws:ecr:${var.region}:${var.aws_account_id}:repository/${var.project}-vaultwarden"
      },
    ]
  })
}

output "ci_vaultwarden_image_role_arn" {
  description = "Role for javaBin/vaultwarden-image CI (ECR push)"
  value       = aws_iam_role.ci_vaultwarden_image.arn
}
