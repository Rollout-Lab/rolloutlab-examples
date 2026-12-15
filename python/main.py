"""Rollout Lab example app for Python. See ../SPEC.md for what every example does.

python main.py                                   offline, with the demo flags in ../shared/flags.json
ROLLOUTLAB_SERVER_KEY=rl_srv_… python main.py    live, against your own project
"""

import json
import os
import sys
from pathlib import Path

from rolloutlab import EvalReason, HttpRequest, HttpResponse, RolloutlabClient

SHARED = Path(__file__).resolve().parent.parent / "shared"
FLAGS = ["banner.holiday", "maintenance.mode", "search.new-ranking", "checkout.layout", "beta.dashboard"]


def shared(file: str) -> str:
    return (SHARED / file).read_text(encoding="utf-8")


def offline_transport(req: HttpRequest) -> HttpResponse:
    """Serves the demo ruleset in place of the API, so the example runs without an account.

    Your app never needs this: pass your server key and the SDK fetches your flags.
    """
    if req.url.endswith("/sdk/v1/flags"):
        return HttpResponse(200, {"content-type": "application/json"}, shared("flags.json").encode())
    return HttpResponse(202)  # events


def describe(r: EvalReason) -> str:
    """'RULE_MATCH paid-plans', 'FALLTHROUGH rollout', 'TARGET_MATCH', 'OFF'…"""
    return " ".join(p for p in (r.kind, r.rule_id or "", "rollout" if r.in_rollout else "") if p)


def show(value: object) -> str:
    """Prints values the way every example does (true/false, not True/False)."""
    return json.dumps(value) if isinstance(value, bool) else str(value)


def main() -> None:
    users = json.loads(shared("users.json"))
    server_key = os.environ.get("ROLLOUTLAB_SERVER_KEY") or None
    live = server_key is not None

    with RolloutlabClient(
        server_key or "rl_srv_offline_demo",
        base_url=os.environ.get("ROLLOUTLAB_URL") or "https://api.rolloutlab.dev",
        transport=None if live else offline_transport,
        poll_interval=30 if live else 0,
        on_error=lambda err: print(err, file=sys.stderr),
    ) as flags:  # waits for the first fetch; closing sends queued events
        print(f"Rollout Lab example app ({'live' if live else 'offline demo flags'})")
        for user in users:
            print("")
            print(
                f"{user['key']}  plan={user['plan']}  country={user['country']}  "
                f"appVersion={user['appVersion']}  email={user['email']}"
            )
            for key in FLAGS:
                # Boolean flags read with is_enabled; detail() also tells you why.
                fallback = "classic" if key == "checkout.layout" else False
                d = flags.detail(key, fallback, user)
                print(f"  {key:<20}{show(d.value):<10}{describe(d.reason)}")

        # What the app does with those values, for one user.
        ben = next(u for u in users if u["key"] == "user-ben")
        print("")
        print(f"As {ben['key']}:")
        if flags.is_enabled("maintenance.mode", ben):
            print("  Down for maintenance")
        if flags.is_enabled("banner.holiday", ben):
            print("  Show the holiday banner")
        print(f"  Search ranking: {'new' if flags.is_enabled('search.new-ranking', ben) else 'current'}")
        print(f"  Checkout: {flags.string_variation('checkout.layout', 'classic', ben)}")
        print(f"  Dashboard: {'beta' if flags.is_enabled('beta.dashboard', ben) else 'current'}")

        # A conversion event, used by experiments to compare variations.
        flags.track("checkout.completed", 49, ben)
        print("  Tracked checkout.completed (49)")


if __name__ == "__main__":
    main()
