#!/usr/bin/env python3
"""Turn an attack's recovered key into a line for work/keys.hex (+ label).
Inputs:  --bits 0101...        bit string, character 0 = key bit 0 (LSB)
         --kv file             lines like 'keyinput12=1' / 'k[12]: 0'
Optional --perm file           'attack_idx fabric_idx' per line (re-map attack bit order)
Unknown/unresolved bits (e.g. 'x', missing) are set per --fill (default 0)."""
import argparse, re
import uc_model as m


def main():
    ap = argparse.ArgumentParser()
    g = ap.add_mutually_exclusive_group(required=True)
    g.add_argument("--bits"); g.add_argument("--kv")
    ap.add_argument("--perm"); ap.add_argument("--fill", type=int, default=0, choices=[0, 1])
    ap.add_argument("--label", required=True); ap.add_argument("--dir", default="work")
    a = ap.parse_args()
    vals = {}
    if a.bits:
        vals = {i: int(c) for i, c in enumerate(a.bits) if c in "01"}
    else:
        pat = re.compile(r"^\s*[A-Za-z_\.\[\]]*?(\d+)\]?\s*[=:]\s*([01])\s*$")
        for ln in open(a.kv):
            mt = pat.match(ln)
            if mt: vals[int(mt.group(1))] = int(mt.group(2))
    if a.perm:
        pm = dict(tuple(map(int, ln.split()[:2])) for ln in open(a.perm) if ln.strip())
        vals = {pm[i]: v for i, v in vals.items() if i in pm}
    key = 0
    for i in range(m.KEYW):
        key |= vals.get(i, a.fill) << i
    missing = m.KEYW - len([i for i in vals if i < m.KEYW])
    ids = len(open(f"{a.dir}/keys.hex").read().split())
    open(f"{a.dir}/keys.hex", "a").write(f"{key:0{(m.KEYW + 3) // 4}x}\n")
    open(f"{a.dir}/keys.labels", "a").write(f"{ids} {a.label}\n")
    print(f"appended key id {ids} ('{a.label}'), {missing} bits filled with {a.fill}")


if __name__ == "__main__":
    main()

