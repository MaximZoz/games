import unittest

from cursor_dispatch import (
    agent_id_from_text,
    build_prompt,
    client_changed,
    issue_numbers_from_pr_body,
    pull_request_number_from_commit,
    ready_for_testing,
    should_start,
)


class DispatchTest(unittest.TestCase):
    def test_starts_only_in_progress(self):
        self.assertTrue(
            should_start(
                {"field_value": {"field_name": "Status", "to": {"name": "In Progress"}}}
            )
        )
        self.assertFalse(
            should_start(
                {"field_value": {"field_name": "Status", "to": {"name": "Testing"}}}
            )
        )
        self.assertFalse(should_start({"field_value": {"field_name": "Priority"}}))

    def test_agent_marker(self):
        text = "старт\n<!-- cursor-agent-id:bc-abcdef12-aaaa -->\nещё"
        self.assertEqual(agent_id_from_text(text), "bc-abcdef12-aaaa")
        self.assertIsNone(agent_id_from_text("просто текст"))

    def test_issue_line_ignores_fixes(self):
        body = "Fixes #9\n\nIssue: #383\n"
        self.assertEqual(issue_numbers_from_pr_body(body), [383])

    def test_merge_commit_points_at_pr(self):
        message = "Merge pull request #655 from MaximZoz/cursor/x\n\nbody"
        self.assertEqual(pull_request_number_from_commit(message), 655)
        self.assertIsNone(pull_request_number_from_commit("обычный коммит"))

    def test_client_paths(self):
        self.assertFalse(client_changed(["server/main.go"]))
        self.assertTrue(client_changed(["client/lib/main.dart"]))

    def test_testing_waits_for_mobile_when_client_changed(self):
        fly = [{"name": "Deploy Fly", "conclusion": "success", "run_number": 2}]
        self.assertTrue(ready_for_testing(["server/main.go"], fly))
        self.assertFalse(ready_for_testing(["client/lib/main.dart"], fly))
        runs = fly + [
            {"name": "Android Play Internal", "conclusion": "success", "run_number": 3},
            {"name": "iOS TestFlight", "conclusion": "cancelled", "run_number": 4},
            {"name": "Deploy Fly", "conclusion": "failure", "run_number": 1},
        ]
        self.assertFalse(ready_for_testing(["client/lib/main.dart"], runs))
        self.assertTrue(ready_for_testing(["server/main.go"], runs))
        runs[2]["conclusion"] = "success"
        self.assertTrue(ready_for_testing(["client/lib/main.dart"], runs))

    def test_prompt_mentions_parent_and_develop(self):
        text = build_prompt(
            {"number": 12, "title": "Кнопка", "body": "Съехала"},
            {"number": 383, "title": "Android", "body": "Сделать приложение"},
        )
        self.assertIn("дочерняя задача у #383", text)
        self.assertIn("Issue: #12", text)
        self.assertIn("develop", text)
        self.assertNotRegex(text, r"(?m)^Fixes #")


if __name__ == "__main__":
    unittest.main()
