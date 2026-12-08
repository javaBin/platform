# Run: terraform -chdir=terraform/modules/service-bucket test
# Guards S3.5: every service bucket denies requests that are not TLS.

mock_provider "aws" {}

variables {
  name           = "data"
  team           = "testteam"
  aws_account_id = "123456789012"
  service        = "web"
  versioning     = false
  expire_days    = 0
}

run "denies_insecure_transport" {
  command = apply

  assert {
    condition     = strcontains(aws_s3_bucket_policy.tls_only.policy, "\"aws:SecureTransport\":\"false\"")
    error_message = "Bucket policy must deny requests where aws:SecureTransport is false."
  }

  assert {
    condition     = strcontains(aws_s3_bucket_policy.tls_only.policy, "\"Effect\":\"Deny\"")
    error_message = "The TLS statement must be a Deny."
  }
}
