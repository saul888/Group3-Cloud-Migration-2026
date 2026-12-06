#!/usr/bin/env python3
"""Audit active regular containers owned by Deployments, StatefulSets and DaemonSets."""
import json
import subprocess

def get(resource):
    return json.loads(subprocess.check_output(
        ["kubectl", "get", resource, "-A", "-o", "json"]
    ))["items"]

rsmap = {}
for r in get("replicasets"):
    m = r["metadata"]
    for o in m.get("ownerReferences", []):
        if o.get("controller") and o["kind"] == "Deployment":
            rsmap[(m["namespace"], m["name"])] = o["name"]

types, incomplete = set(), set()
instances = passed = 0
for p in get("pods"):
    m = p["metadata"]
    if m.get("deletionTimestamp") or p["status"].get("phase") in ["Succeeded", "Failed"]:
        continue
    owners = [o for o in m.get("ownerReferences", []) if o.get("controller")]
    if not owners:
        continue
    owner = owners[0]
    kind, name, ns = owner["kind"], owner["name"], m["namespace"]
    if kind == "ReplicaSet":
        name = rsmap.get((ns, name))
        if not name:
            continue
        kind = "Deployment"
    if kind not in ["Deployment", "StatefulSet", "DaemonSet"]:
        continue
    for c in p["spec"]["containers"]:
        key = (ns, kind, name, c["name"])
        types.add(key)
        instances += 1
        missing = [x for x in ["readinessProbe", "livenessProbe"] if x not in c]
        for t in ["requests", "limits"]:
            for k in ["cpu", "memory"]:
                if k not in c.get("resources", {}).get(t, {}):
                    missing.append(t + "/" + k)
        if missing:
            incomplete.add(key)
            print("MISSING:", ns, m["name"], c["name"], missing)
        else:
            passed += 1
print("Configured workload container types:", len(types-incomplete), "/", len(types))
print("Configured live container instances:", passed, "/", instances)
if not instances or incomplete:
    raise SystemExit("FAIL: Empty audit or incomplete container configurations")
print("PASS: All audited live containers have probes and resources.")
