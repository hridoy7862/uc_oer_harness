#!/usr/bin/env python3
"""Generate labelled candidate keys + independent Python-computed expectations."""
import argparse, os, random
import uc_model as m


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--outdir", default="work")
    ap.add_argument("--seed", type=int, default=1)
    a = ap.parse_args()
    os.makedirs(a.outdir, exist_ok=True)
    rng = random.Random(a.seed)
    ref, node_of = m.build_key()
    assert all(m.fabric_eval(ref, x) == m.golden(x) for x in range(1 << m.NIN)), "reference key is wrong"

    keys = [("ref", ref)]
    keys.append(("dontcare_rand_a", m.build_key(random.Random(a.seed + 100))[0]))
    keys.append(("dontcare_rand_b", m.build_key(random.Random(a.seed + 200))[0]))
    keys.append(("dontcare_rand_c", m.build_key(random.Random(a.seed + 300))[0]))
    keys.append(("flip_dead_lut_spare_node", ref ^ (1 << ((m.NN - 1) * m.NODEW + 2))))
    keys.append(("flip_active_G17_lut0", ref ^ (1 << (node_of["G17"] * m.NODEW + 0))))
    keys.append(("flip_active_G9_lut3", ref ^ (1 << (node_of["G9"] * m.NODEW + 3))))
    so = lambda o: m.NN * m.NODEW + o * m.SELW
    swp = ref
    for b in range(m.SELW):                                        # swap output selects 0 and 1
        b0, b1 = (ref >> (so(0) + b)) & 1, (ref >> (so(1) + b)) & 1
        swp = (swp & ~(1 << (so(0) + b)) & ~(1 << (so(1) + b))) | (b1 << (so(0) + b)) | (b0 << (so(1) + b))
    keys.append(("swap_out_sel_0_1", swp))
    for k in (1, 2, 4, 8, 16, 32, 64, m.KEYW // 2):
        pos, k2 = rng.sample(range(m.KEYW), k), ref
        for p in pos:
            k2 ^= 1 << p
        keys.append((f"rand_flip_k{k}", k2))
    keys.append(("random_a", rng.getrandbits(m.KEYW)))
    keys.append(("random_b", rng.getrandbits(m.KEYW)))
    keys.append(("all_zero", 0))
    keys.append(("all_one", (1 << m.KEYW) - 1))

    hexw = (m.KEYW + 3) // 4
    with open(f"{a.outdir}/keys.hex", "w") as fk, open(f"{a.outdir}/keys.labels", "w") as fl, \
         open(f"{a.outdir}/expected.csv", "w") as fe:
        fe.write("key_id,label,mism_vec,bit_errs,key_bit_errs\n")
        for i, (lab, k) in enumerate(keys):
            fk.write(f"{k:0{hexw}x}\n"); fl.write(f"{i} {lab}\n")
            mm, be = m.metrics(k)
            fe.write(f"{i},{lab},{mm},{be},{bin(k ^ ref).count('1')}\n")
    print(f"KEYW={m.KEYW} NIN={m.NIN} NOUT={m.NOUT} NN={m.NN} SELW={m.SELW}; wrote {len(keys)} keys to {a.outdir}/")


if __name__ == "__main__":
    main()

