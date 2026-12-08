"""Tests for atomic alert claims — run: python3 -m unittest discover -s terraform/lambda-src/tests"""

import unittest

from test_slack_alert_ecs import FakeTable, load


class UnavailableTable(FakeTable):
    def put_item(self, Item, ConditionExpression=None):
        raise RuntimeError("dynamodb unavailable")


class ClaimFindingAlertTests(unittest.TestCase):
    def test_first_claim_wins_second_is_refused(self):
        mod = load(FakeTable())
        self.assertTrue(mod.claim_finding_alert("k1"))
        self.assertFalse(mod.claim_finding_alert("k1"))

    def test_different_keys_are_independent(self):
        mod = load(FakeTable())
        self.assertTrue(mod.claim_finding_alert("k1"))
        self.assertTrue(mod.claim_finding_alert("k2"))

    def test_unavailable_table_fails_open(self):
        mod = load(UnavailableTable())
        self.assertTrue(mod.claim_finding_alert("k1"))


if __name__ == "__main__":
    unittest.main()
