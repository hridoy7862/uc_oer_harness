#!/usr/bin/env python3
"""Merge SV results with labels, cross-check against the independent Python model."""
import argparse, csv, sys


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--results", default="work/uc_results.csv")
    ap.add_argument("--labels", default="work/keys.labels")
    ap.add_argument("--expected", default="work/expected.csv")
    a = ap.parse_args()
    labels = {}
    try:
        for ln in open(a.labels):
            i, lab = ln.split(None, 1); labels[int(i)] = lab.strip()
    except OSError:
        pass
    exp = {}
    try:
        for r in csv.DictReader(open(a.expected)):
            exp[int(r["key_id"])] = r
    except OSError:
        pass
    rows = list(csv.DictReader(open(a.results)))
    nout = sum(1 for k in rows[0] if k.startswith("out_err"))
    print(f"{'id':>3} {'label':<26}{'OER':>9}{'HD':>9}{'key_bit_err':>13}  {'verdict':<22}{'py-xcheck':>10}")
    bad = 0
    for r in rows:
        i, v, mm = int(r["key_id"]), int(r["vectors"]), int(r["mism_vec"])
        be, kb = int(r["bit_errs"]), int(r["key_bit_errs"])
        oer, hd = mm / v, be / (v * nout)
        chk = "n/a"
        if i in exp and v == 2 ** 7 and r["exhaustive"] == "1":
            ok = (mm, be, kb) == (int(exp[i]["mism_vec"]), int(exp[i]["bit_errs"]), int(exp[i]["key_bit_errs"]))
            chk = "OK" if ok else "MISMATCH"; bad += not ok
        print(f"{i:>3} {labels.get(i, '-'):<26}{oer:>9.4f}{hd:>9.4f}{kb:>13d}  {r['verdict']:<22}{chk:>10}")
    print("\nkey_bit_err = Hamming distance of the key to the reference bitstream.")
    print("Equivalent keys with many bit errors prove bit accuracy != functional correctness.")
    if bad:
        print(f"\n!! {bad} key(s) disagree between SV harness and Python model"); sys.exit(1)


if __name__ == "__main__":
    main()

