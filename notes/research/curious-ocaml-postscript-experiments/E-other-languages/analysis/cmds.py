import json, os, re, sys
P, mp = sys.argv[1], sys.argv[2]
for line in open(mp):
    aid, label, rd = line.rstrip("\n").split("\t")
    f = os.path.join(P, "agent-%s.jsonl" % aid)
    for l in open(f):
        e = json.loads(l); msg = e.get("message") or {}
        if e.get("type") == "assistant" and isinstance(msg.get("content"), list):
            for c in msg["content"]:
                if c.get("type") == "tool_use" and c["name"] in ("Bash", "bash"):
                    cmd = c["input"].get("command", "")
                    # drop heredoc bodies
                    out, skip = [], None
                    for ln in cmd.splitlines():
                        if skip:
                            if ln.strip() == skip: skip = None
                            continue
                        m = re.search(r"<<-?\s*['\"]?(\w+)['\"]?", ln)
                        out.append(ln[:160])
                        if m: skip = m.group(1)
                    print("%s [%s] %s" % (label, c["name"], " ; ".join(out).replace(rd, "<RD>")[:400]))
                elif c.get("type") == "tool_use" and c["name"] not in ("SubagentHandback",):
                    print("%s [%s] %s" % (label, c["name"], json.dumps(c["input"])[:150].replace(rd, "<RD>")))
