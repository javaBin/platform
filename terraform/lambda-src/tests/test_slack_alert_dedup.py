"""Tests for Security Hub finding dedup keys — run: python3 -m unittest discover -s terraform/lambda-src/tests"""

import unittest

from test_slack_alert_ecs import FakeTable, load


def ecr_finding(digest, title="CVE-2026-1 - openssl", repo="cdk-hnb659fds-container-assets"):
    return {
        "Title": title,
        "Resources": [{
            "Type": "AwsEcrContainerImage",
            "Id": f"arn:aws:ecr:eu-central-1:111111111111:repository/{repo}/sha256:{digest}",
            "Details": {"AwsEcrContainerImage": {"RepositoryName": repo, "ImageDigest": f"sha256:{digest}"}},
        }],
    }


class FindingDedupKeyTests(unittest.TestCase):
    def setUp(self):
        self.mod = load(FakeTable())

    def test_same_cve_on_two_digests_of_one_repo_shares_key(self):
        a = self.mod._finding_dedup_key(ecr_finding("aaa"))
        b = self.mod._finding_dedup_key(ecr_finding("bbb"))
        self.assertEqual(a, b)

    def test_different_cve_on_same_repo_has_different_key(self):
        a = self.mod._finding_dedup_key(ecr_finding("aaa", title="CVE-2026-1 - openssl"))
        b = self.mod._finding_dedup_key(ecr_finding("aaa", title="CVE-2026-2 - curl"))
        self.assertNotEqual(a, b)

    def test_non_ecr_finding_keeps_resource_key(self):
        f = {"Title": "S3 bucket is public", "Resources": [{"Type": "AwsS3Bucket", "Id": "arn:aws:s3:::b1"}]}
        g = {"Title": "S3 bucket is public", "Resources": [{"Type": "AwsS3Bucket", "Id": "arn:aws:s3:::b2"}]}
        self.assertNotEqual(self.mod._finding_dedup_key(f), self.mod._finding_dedup_key(g))
        self.assertTrue(self.mod._finding_dedup_key(f).startswith("arn:aws:s3:::b1:"))


if __name__ == "__main__":
    unittest.main()
