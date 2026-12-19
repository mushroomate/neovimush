#!/usr/bin/env python3
"""Minimal LSP server for 按键精灵 Q language (ft=q).

Provides document symbols only:
  - Sub / Function / Event  definitions (block range: def -> matching End)
  - Dim / Dimenv             variable declarations
That is enough for lspsaga outline + fzf-lua symbol pickers.
"""
import sys
import json
import re

DEF_RE = re.compile(r"^[ \t]*(?P<kw>Sub|Function|Event)[ \t]+(?P<name>[^\s(]+)", re.IGNORECASE)
END_RE = re.compile(r"^[ \t]*End([ \t]+(?:Sub|Function|Event))?[ \t]*$", re.IGNORECASE)
DIM_RE = re.compile(r"^[ \t]*(?:Dim|Dimenv)[ \t]+(?P<name>[^\s(]+)", re.IGNORECASE)

KIND_FUNCTION = 12
KIND_VARIABLE = 13
KIND_EVENT = 23


def collect_symbols(lines):
    n = len(lines)
    defs = []
    for i, ln in enumerate(lines):
        m = DEF_RE.match(ln)
        if m:
            defs.append((i, m.group("kw"), m.group("name"), None))
            continue
        m = DIM_RE.match(ln)
        if m:
            defs.append((i, "Dim", m.group("name"), i))

    out = []
    for start, kw, name, fixed_end in defs:
        if fixed_end is not None:
            end = fixed_end
        else:
            end = n - 1
            for j in range(start + 1, n):
                if END_RE.match(lines[j]):
                    end = j
                    break
                if DEF_RE.match(lines[j]):
                    end = max(start, j - 1)
                    break
            end = max(start, end)

        if kw == "Dim":
            kind, detail = KIND_VARIABLE, "variable"
        elif kw.lower() == "event":
            kind, detail = KIND_EVENT, "event"
        elif kw.lower() == "sub":
            kind, detail = KIND_FUNCTION, "sub"
        else:
            kind, detail = KIND_FUNCTION, "function"

        rng = {
            "start": {"line": start, "character": 0},
            "end": {"line": end, "character": 0},
        }
        out.append({
            "name": name,
            "kind": kind,
            "detail": detail,
            "range": rng,
            "selectionRange": {
                "start": {"line": start, "character": 0},
                "end": {"line": start, "character": 0},
            },
        })
    return out


class Doc:
    def __init__(self, text=""):
        self.lines = text.splitlines()


def main():
    stdin, stdout = sys.stdin.buffer, sys.stdout.buffer
    docs = {}

    def send(obj):
        data = json.dumps(obj).encode("utf-8")
        stdout.write(b"Content-Length: %d\r\n\r\n" % len(data))
        stdout.write(data)
        stdout.flush()

    def read():
        length = 0
        while True:
            line = stdin.readline()
            if not line:
                return None
            if line in (b"\r\n", b"\n"):
                break
            if line[:15].lower() == b"content-length:":
                length = int(line[15:].strip())
        if not length:
            return None
        return json.loads(stdin.read(length))

    while True:
        msg = read()
        if msg is None:
            break
        method = msg.get("method")
        mid = msg.get("id")

        if method == "initialize":
            send({"jsonrpc": "2.0", "id": mid, "result": {
                "capabilities": {
                    "textDocumentSync": {"openClose": True, "change": 1},
                    "documentSymbolProvider": True,
                },
                "serverInfo": {"name": "q_oss", "version": "0.1.0"},
            }})
        elif method == "shutdown":
            send({"jsonrpc": "2.0", "id": mid, "result": None})
        elif method == "exit":
            break
        elif method == "textDocument/didOpen":
            td = msg["params"]["textDocument"]
            docs[td["uri"]] = Doc(td.get("text", ""))
        elif method == "textDocument/didChange":
            uri = msg["params"]["textDocument"]["uri"]
            if uri in docs:
                docs[uri] = Doc(msg["params"]["contentChanges"][-1]["text"])
        elif method == "textDocument/didClose":
            docs.pop(msg["params"]["textDocument"]["uri"], None)
        elif method == "textDocument/documentSymbol":
            uri = msg["params"]["textDocument"]["uri"]
            doc = docs.get(uri)
            send({"jsonrpc": "2.0", "id": mid,
                  "result": collect_symbols(doc.lines) if doc else []})


if __name__ == "__main__":
    main()