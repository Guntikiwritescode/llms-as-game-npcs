"""A stand-in for the ruler's model in the tests: answers after a set game time."""

import json

from hq_general import default_plan


class FakeModel:

    def __init__(self, latency=100.0, reply=None):
        self.latency, self.reply = latency, reply
        self.busy_until = None
        self.waiting, self.done = [], []
        self.asked = []

    def submit(self, req, now):
        self.waiting.append(req)
        self.asked.append((now, req["side"], req["kind"]))

    def poll(self, now):
        out = []
        if self.busy_until is not None and now >= self.busy_until:
            req = self.cur
            self.busy_until = None
            try:
                out.append((req["id"], self.reply(req) if self.reply else default_fake_reply(req), self.latency))
            except Exception as e:
                out.append((req["id"], e, self.latency))
        if self.busy_until is None and self.waiting:
            self.cur = self.waiting.pop(0)
            self.busy_until = now + self.latency
        return out


def default_fake_reply(req):
    if req["kind"] == "plan":
        return json.dumps(default_plan(req["culture"], req["traits"]))
    n = req["n"]
    if n == 1:
        return json.dumps({"decision": "none", "where": "centre", "say": "Hold to the plan."})
    if n == 2:
        return json.dumps({"decision": "commit_reserve", "where": "centre", "say": "Send in the reserve."})
    return json.dumps({"decision": "horn_advance", "where": "centre", "say": "Forward!"})
