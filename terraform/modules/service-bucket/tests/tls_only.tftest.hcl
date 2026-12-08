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
    condition = anytrue([
      for st in jsondecode(aws_s3_bucket_policy.tls_only.policy).Statement :
      st.Effect == "Deny"
      && st.Principal == "*"
      && st.Action == "s3:*"
      && st.Condition.Bool["aws:SecureTransport"] == "false"
      && contains(st.Resource, aws_s3_bucket.this.arn)
      && contains(st.Resource, "${aws_s3_bucket.this.arn}/*")
    ])
    error_message = "Bucket policy must deny every action on the bucket and its objects when aws:SecureTransport is false."
  }
}
