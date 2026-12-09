#!/usr/bin/env python3
"""События доски GitHub → облачный агент Cursor и колонка Testing.

Секреты: CURSOR_API_KEY и, для чужой доски пользователя, PROJECTS_TOKEN
(classic PAT: repo + project). GITHUB_TOKEN хватает на комментарии к issue.
"""

from __future__ import annotations

import json
import os
import re
import sys
import urllib.error
import urllib.request
from typing import Any

IN_PROGRESS = "In Progress"
TESTING = "Testing"
MARKER = re.compile(r"cursor-agent-id:(bc-[0-9a-fA-F-]{8,})")
ISSUE_LINE = re.compile(r"(?m)^Issue:\s*#(\d+)\s*$")
FLY = "Deploy Fly"
ANDROID = "Android Play Internal"
IOS = "iOS TestFlight"


def status_name(changes: dict[str, Any] | None) -> str | None:
    field = (changes or {}).get("field_value") or {}
    if field.get("field_name") != "Status":
        return None
    to = field.get("to") or {}
    name = to.get("name")
    return name if isinstance(name, str) else None


def should_start(changes: dict[str, Any] | None) -> bool:
    return status_name(changes) == IN_PROGRESS


def agent_id_from_text(text: str) -> str | None:
    found = MARKER.findall(text or "")
    return found[-1] if found else None


def issue_numbers_from_pr_body(body: str) -> list[int]:
    return [int(n) for n in ISSUE_LINE.findall(body or "")]


def pull_request_number_from_commit(message: str) -> int | None:
    match = re.search(r"Merge pull request #(\d+)", message or "")
    return int(match.group(1)) if match else None


def client_changed(files: list[str]) -> bool:
    for path in files:
        if path.startswith("client/") or path in {
            ".github/workflows/android-internal.yml",
            ".github/workflows/ios-testflight.yml",
        }:
            return True
    return False


def _latest(runs: list[dict[str, Any]], name: str) -> dict[str, Any] | None:
    matched = [r for r in runs if r.get("name") == name]
    if not matched:
        return None

    def key(row: dict[str, Any]) -> tuple:
        return (row.get("run_number") or 0, row.get("updated_at") or "")

    return max(matched, key=key)


def ready_for_testing(files: list[str], runs: list[dict[str, Any]]) -> bool:
    """Карточка едет в Testing, когда DEV-выкладки этого коммита зелёные.

    Fly нужен всегда. Android и iOS нужны, только если в коммите есть клиент.
    Незавершённый или отменённый прогон не считается.
    """

    fly = _latest(runs, FLY)
    if not fly or fly.get("conclusion") != "success":
        return False
    if not client_changed(files):
        return True
    android = _latest(runs, ANDROID)
    ios = _latest(runs, IOS)
    return bool(
        android
        and android.get("conclusion") == "success"
        and ios
        and ios.get("conclusion") == "success"
    )


def build_prompt(issue: dict[str, Any], parent: dict[str, Any] | None) -> str:
    number = issue["number"]
    title = (issue.get("title") or "").strip()
    body = (issue.get("body") or "").strip() or "(описания нет)"
    lines = [
        f"Задача GitHub #{number}: {title}",
        "",
        body,
        "",
    ]
    if parent:
        lines += [
            f"Это дочерняя задача у #{parent['number']}: {parent.get('title') or ''}",
            "Родитель уже в проверке. Правь только то, что написано в дочерней задаче.",
            "Текст родителя, чтобы не задеть лишнее:",
            (parent.get("body") or "").strip() or "(описания нет)",
            "",
        ]
    lines += [
        "Сделай эту задачу в репозитории games.",
        "Ветка от develop. Пул-реквест только в develop, не в main.",
        "Если пул-реквест открылся в main, переведи его базу на develop и не вливай.",
        "Не вливай и не деплой.",
        "В описании пул-реквеста отдельной строкой, без слов Fixes, Closes и Resolves:",
        f"Issue: #{number}",
        "Комментарии к задаче после старта — поправки в этот же пул-реквест.",
    ]
    return "\n".join(lines)


def _request(url: str, token: str, payload: dict[str, Any] | None, basic: bool) -> dict[str, Any]:
    data = None if payload is None else json.dumps(payload).encode()
    if basic:
        import base64

        auth = "Basic " + base64.b64encode(f"{token}:".encode()).decode()
    else:
        auth = f"Bearer {token}"
    req = urllib.request.Request(
        url,
        data=data,
        method="GET" if payload is None else "POST",
        headers={
            "Authorization": auth,
            "Accept": "application/vnd.github+json",
            "Content-Type": "application/json",
            "User-Agent": "games-cursor-dispatch",
        },
    )
    try:
        with urllib.request.urlopen(req, timeout=60) as resp:
            raw = resp.read().decode()
    except urllib.error.HTTPError as exc:
        detail = exc.read().decode(errors="replace")
        if exc.code == 409 and "agent_busy" in detail:
            raise Busy(detail) from exc
        raise SystemExit(f"HTTP {exc.code} {url}: {detail}") from exc
    return json.loads(raw) if raw else {}


class Busy(Exception):
    pass


def graphql(token: str, query: str, variables: dict[str, Any]) -> dict[str, Any]:
    body = _request(
        "https://api.github.com/graphql",
        token,
        {"query": query, "variables": variables},
        basic=False,
    )
    if body.get("errors"):
        raise SystemExit(json.dumps(body["errors"], ensure_ascii=False))
    return body.get("data") or {}


ISSUE_QUERY = """
query($id: ID!) {
  node(id: $id) {
    ... on Issue {
      number
      title
      body
      repository { nameWithOwner }
      parent { number title body }
      projectItems(first: 20) {
        nodes {
          id
          project { id }
          fieldValueByName(name: "Status") {
            ... on ProjectV2ItemFieldSingleSelectValue {
              name
              field {
                ... on ProjectV2SingleSelectField {
                  id
                  options { id name }
                }
              }
            }
          }
        }
      }
    }
  }
}
"""


def load_issue(token: str, node_id: str) -> dict[str, Any]:
    data = graphql(token, ISSUE_QUERY, {"id": node_id})
    issue = data.get("node")
    if not issue or "number" not in issue:
        raise SystemExit(f"Узел {node_id} не issue")
    return issue


def issue_node_id(token: str, repo: str, number: int) -> str:
    owner, name = repo.split("/", 1)
    query = """
    query($owner: String!, $name: String!, $number: Int!) {
      repository(owner: $owner, name: $name) {
        issue(number: $number) { id }
      }
    }
    """
    data = graphql(token, query, {"owner": owner, "name": name, "number": number})
    node = ((data.get("repository") or {}).get("issue") or {}).get("id")
    if not node:
        raise SystemExit(f"Нет issue #{number} в {repo}")
    return node


def project_status(issue: dict[str, Any]) -> str | None:
    for item in (issue.get("projectItems") or {}).get("nodes") or []:
        value = item.get("fieldValueByName") or {}
        name = value.get("name")
        if isinstance(name, str):
            return name
    return None


def set_status(token: str, issue: dict[str, Any], target: str) -> int:
    mutation = """
    mutation($project: ID!, $item: ID!, $field: ID!, $option: String!) {
      updateProjectV2ItemFieldValue(input: {
        projectId: $project
        itemId: $item
        fieldId: $field
        value: { singleSelectOptionId: $option }
      }) { projectV2Item { id } }
    }
    """
    updated = 0
    for item in (issue.get("projectItems") or {}).get("nodes") or []:
        value = item.get("fieldValueByName") or {}
        field = value.get("field") or {}
        options = field.get("options") or []
        option = next((o for o in options if o.get("name") == target), None)
        if not option or not field.get("id"):
            continue
        if value.get("name") == target:
            continue
        graphql(
            token,
            mutation,
            {
                "project": item["project"]["id"],
                "item": item["id"],
                "field": field["id"],
                "option": option["id"],
            },
        )
        updated += 1
    return updated


def add_to_parent_projects(token: str, child_id: str, parent: dict[str, Any]) -> int:
    mutation = """
    mutation($project: ID!, $content: ID!) {
      addProjectV2ItemById(input: { projectId: $project, contentId: $content }) {
        item { id }
      }
    }
    """
    added = 0
    seen: set[str] = set()
    for item in (parent.get("projectItems") or {}).get("nodes") or []:
        project_id = (item.get("project") or {}).get("id")
        if not project_id or project_id in seen:
            continue
        seen.add(project_id)
        graphql(token, mutation, {"project": project_id, "content": child_id})
        added += 1
    return added


def comment(token: str, repo: str, number: int, body: str) -> None:
    owner, name = repo.split("/", 1)
    _request(
        f"https://api.github.com/repos/{owner}/{name}/issues/{number}/comments",
        token,
        {"body": body},
        basic=False,
    )


def list_comments(token: str, repo: str, number: int) -> str:
    owner, name = repo.split("/", 1)
    url = f"https://api.github.com/repos/{owner}/{name}/issues/{number}/comments?per_page=100"
    req = urllib.request.Request(
        url,
        headers={
            "Authorization": f"Bearer {token}",
            "Accept": "application/vnd.github+json",
            "User-Agent": "games-cursor-dispatch",
        },
    )
    with urllib.request.urlopen(req, timeout=60) as resp:
        rows = json.loads(resp.read().decode())
    return "\n".join(row.get("body") or "" for row in rows)


def create_agent(api_key: str, prompt: str, repo: str, number: int) -> dict[str, Any]:
    return _request(
        "https://api.cursor.com/v1/agents",
        api_key,
        {
            "prompt": {"text": prompt},
            "name": f"games #{number}"[:100],
            "repos": [
                {
                    "url": f"https://github.com/{repo}",
                    "startingRef": "develop",
                }
            ],
            "autoCreatePR": False,
        },
        basic=True,
    )


def follow_up(api_key: str, agent_id: str, text: str) -> dict[str, Any]:
    return _request(
        f"https://api.cursor.com/v1/agents/{agent_id}/runs",
        api_key,
        {"prompt": {"text": text}},
        basic=True,
    )


def _event() -> dict[str, Any]:
    path = os.environ["EVENT_PATH"]
    with open(path, encoding="utf-8") as fh:
        return json.load(fh)


def _repo() -> str:
    return os.environ["REPO"]


def _gh() -> str:
    return os.environ["GH_TOKEN"]


def _projects() -> str:
    return os.environ.get("PROJECTS_TOKEN") or os.environ["GH_TOKEN"]


def _cursor() -> str:
    key = os.environ.get("CURSOR_API_KEY") or ""
    if not key:
        raise SystemExit(
            "Нет секрета CURSOR_API_KEY. Dashboard Cursor → API Keys, "
            "затем GitHub → Settings → Secrets → Actions."
        )
    return key


def cmd_start() -> None:
    event = _event()
    item = event.get("projects_v2_item") or {}
    if item.get("content_type") != "Issue":
        print("Не issue, пропуск")
        return
    if not should_start(event.get("changes")):
        print("Статус не In Progress, пропуск")
        return
    issue = load_issue(_gh(), item["content_node_id"])
    if issue["repository"]["nameWithOwner"].lower() != _repo().lower():
        print("Issue из другого репозитория, пропуск")
        return
    existing = agent_id_from_text(list_comments(_gh(), _repo(), issue["number"]))
    if existing:
        print(f"Агент уже есть: {existing}")
        try:
            follow_up(
                _cursor(),
                existing,
                "Карточку снова поставили в In Progress. Продолжай тот же пул-реквест в develop.",
            )
        except Busy:
            comment(
                _gh(),
                _repo(),
                issue["number"],
                "Агент ещё работает над прошлым шагом. Новая поправка подождёт, пока он закончит.",
            )
        return
    parent = issue.get("parent")
    result = create_agent(_cursor(), build_prompt(issue, parent), _repo(), issue["number"])
    agent = result.get("agent") or {}
    agent_id = agent.get("id") or ""
    url = agent.get("url") or ""
    if not agent_id:
        raise SystemExit(f"Cursor не вернул агента: {result}")
    comment(
        _gh(),
        _repo(),
        issue["number"],
        "\n".join(
            [
                "Агент взял задачу. Пул-реквест будет в `develop`.",
                url,
                f"<!-- cursor-agent-id:{agent_id} -->",
            ]
        ),
    )
    print(agent_id)


def cmd_comment() -> None:
    event = _event()
    comment_body = (event.get("comment") or {}).get("body") or ""
    user = (event.get("comment") or {}).get("user") or {}
    if user.get("type") == "Bot" or agent_id_from_text(comment_body):
        print("Служебный комментарий, пропуск")
        return
    issue_info = event.get("issue") or {}
    number = issue_info.get("number")
    if not number or issue_info.get("pull_request"):
        print("Не комментарий к задаче, пропуск")
        return
    node_id = issue_node_id(_gh(), _repo(), int(number))
    issue = load_issue(_gh(), node_id)
    if project_status(issue) != IN_PROGRESS:
        print("Задача не в In Progress, комментарий не отправляю")
        return
    agent_id = agent_id_from_text(list_comments(_gh(), _repo(), int(number)))
    if not agent_id:
        print("Агент ещё не назначен")
        return
    text = (
        f"Поправка к задаче #{number} от @{user.get('login') or 'user'}:\n\n"
        f"{comment_body.strip()}\n\n"
        "Внеси её в тот же пул-реквест в develop. Не вливай и не деплой."
    )
    try:
        follow_up(_cursor(), agent_id, text)
    except Busy:
        comment(
            _gh(),
            _repo(),
            int(number),
            "Агент ещё работает. Повторите комментарий, когда он закончит текущий шаг.",
        )
        return
    print(agent_id)


def cmd_adopt() -> None:
    event = _event()
    issue_info = event.get("issue") or {}
    number = issue_info.get("number")
    if not number:
        return
    node_id = issue_node_id(_projects(), _repo(), int(number))
    issue = load_issue(_projects(), node_id)
    parent = issue.get("parent")
    if not parent:
        print("Не дочерняя задача")
        return
    parent_id = issue_node_id(_projects(), _repo(), int(parent["number"]))
    parent_issue = load_issue(_projects(), parent_id)
    added = add_to_parent_projects(_projects(), node_id, parent_issue)
    print(f"Добавлено на доски: {added}")


def cmd_testing() -> None:
    sha = os.environ["HEAD_SHA"]
    owner, name = _repo().split("/", 1)
    commit = _request(
        f"https://api.github.com/repos/{owner}/{name}/commits/{sha}",
        _gh(),
        None,
        basic=False,
    )
    files = [row.get("filename") or "" for row in commit.get("files") or []]
    runs_body = _request(
        f"https://api.github.com/repos/{owner}/{name}/actions/runs?head_sha={sha}&per_page=50",
        _gh(),
        None,
        basic=False,
    )
    runs = []
    for row in runs_body.get("workflow_runs") or []:
        runs.append(
            {
                "name": row.get("name"),
                "conclusion": row.get("conclusion"),
                "status": row.get("status"),
                "run_number": row.get("run_number") or 0,
                "updated_at": row.get("updated_at") or "",
            }
        )
    if not ready_for_testing(files, runs):
        print("Выкладки ещё не все зелёные")
        return
    search = _request(
        "https://api.github.com/search/issues?q="
        + urllib.request.quote(f"repo:{_repo()} is:pr is:merged sha:{sha}"),
        _gh(),
        None,
        basic=False,
    )
    bodies = [pr.get("body") or "" for pr in search.get("items") or []]
    if not bodies:
        message = ((commit.get("commit") or {}).get("message")) or ""
        pr_number = pull_request_number_from_commit(message)
        if pr_number:
            pr = _request(
                f"https://api.github.com/repos/{owner}/{name}/pulls/{pr_number}",
                _gh(),
                None,
                basic=False,
            )
            bodies.append(pr.get("body") or "")
    numbers: list[int] = []
    for body in bodies:
        numbers.extend(issue_numbers_from_pr_body(body))
    moved = 0
    for number in dict.fromkeys(numbers):
        node_id = issue_node_id(_projects(), _repo(), number)
        issue = load_issue(_projects(), node_id)
        if project_status(issue) != IN_PROGRESS:
            continue
        moved += set_status(_projects(), issue, TESTING)
    print(f"Перенесено в Testing: {moved}")


def main() -> None:
    command = sys.argv[1] if len(sys.argv) > 1 else ""
    commands = {
        "start": cmd_start,
        "comment": cmd_comment,
        "adopt": cmd_adopt,
        "testing": cmd_testing,
    }
    fn = commands.get(command)
    if not fn:
        raise SystemExit(f"Команда: {' '.join(commands)}")
    fn()


if __name__ == "__main__":
    main()
