#!/usr/bin/env python3
"""번역이 빠진 글을 찾는다. 사용: python3 tools/i18n-check.py
Tr.t("한국어") / Tr.f("한국어 {n}", ...) 에 쓴 글이 TrEn/TrJa.qml 에 모두 있는지 본다 (없으면 화면에 한국어가 그대로 나온다)."""
import json, pathlib, re, sys

Q = pathlib.Path(__file__).resolve().parent.parent / "airootfs/home/sensei/.config/quickshell"
STR = r'"((?:[^"\\]|\\.)*)"'
used = {}
for f in Q.glob("*.qml"):
    if f.name.startswith("Tr"):
        continue
    for m in re.finditer(r"Tr\.[tf]\(\s*" + STR, f.read_text(encoding="utf-8")):
        used.setdefault(json.loads('"' + m.group(1) + '"'), f.name)
bad = 0
for lang in ("En", "Ja"):
    have = {json.loads('"' + m.group(1) + '"') for m in re.finditer(r"^\s*" + STR + r"\s*:", (Q / f"Tr{lang}.qml").read_text(encoding="utf-8"), re.M)}
    for k, f in sorted(used.items()):
        if k not in have:
            bad += 1
            print(f"Tr{lang}.qml 에 없음 ({f}): {k[:60]!r}")
print("빠진 번역", bad, "개 / 쓰는 글", len(used), "개")
sys.exit(1 if bad else 0)
