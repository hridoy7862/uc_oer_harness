#!/usr/bin/env python3
"""Independent Python model of the demo fabric, the s27 golden circuit and the key layout.
Must stay in sync with rtl/uc_params_pkg.sv, rtl/uc_fabric.sv and tb/uc_golden.sv."""

NIN, NOUT, NN = 7, 4, 16
TOT   = NIN + NN
SELW  = (TOT - 1).bit_length()          # == $clog2(TOT)
NODEW = 2 * SELW + 4                    # [selA | selB | lut(4)]
KEYW  = NN * NODEW + NOUT * SELW        # node fields, then NOUT output selects

SIGS_IN = ["G0", "G1", "G2", "G3", "G5", "G6", "G7"]      # x[0] .. x[6]
OUTS    = ["G17", "G10", "G11", "G13"]                    # y[0] .. y[3]
GATES = [("G14", "NOT",  ["G0"]),        ("G17", "NOT", ["G11"]),
         ("G8",  "AND",  ["G14", "G6"]), ("G15", "OR",  ["G12", "G8"]),
         ("G16", "OR",   ["G3", "G8"]),  ("G9",  "NAND", ["G16", "G15"]),
         ("G10", "NOR",  ["G14", "G11"]),("G11", "NOR", ["G5", "G9"]),
         ("G12", "NOR",  ["G1", "G7"]),  ("G13", "NOR", ["G2", "G12"])]
F = {"NOT":  lambda a, b: 1 - a,      "AND": lambda a, b: a & b,
     "OR":   lambda a, b: a | b,      "NAND": lambda a, b: 1 - (a & b),
     "NOR":  lambda a, b: 1 - (a | b)}


def topo_order():
    known, order, pending = set(SIGS_IN), [], list(GATES)
    while pending:
        rest = []
        for g in pending:
            if all(i in known for i in g[2]):
                order.append(g); known.add(g[0])
            else:
                rest.append(g)
        if len(rest) == len(pending):
            raise RuntimeError("combinational loop in GATES")
        pending = rest
    return order


def golden(x):
    v = {n: (x >> i) & 1 for i, n in enumerate(SIGS_IN)}
    for o, t, ins in topo_order():
        v[o] = F[t](v[ins[0]], v[ins[-1]])
    return sum(v[n] << i for i, n in enumerate(OUTS))


def fabric_eval(key, x):
    s = [0] * TOT
    for i in range(NIN):
        s[i] = (x >> i) & 1
    for i in range(NN):
        fld = (key >> (i * NODEW)) & ((1 << NODEW) - 1)
        sa, sb, lut = (fld >> (SELW + 4)) & ((1 << SELW) - 1), (fld >> 4) & ((1 << SELW) - 1), fld & 0xF
        a = s[sa] if sa < NIN + i else 0
        b = s[sb] if sb < NIN + i else 0
        s[NIN + i] = (lut >> (b * 2 + a)) & 1
    y = 0
    for o in range(NOUT):
        so = (key >> (NN * NODEW + o * SELW)) & ((1 << SELW) - 1)
        y |= (s[so] if so < TOT else 0) << o
    return y


def build_key(rng=None):
    """Reference key. With rng: randomise every don't-care field (functionally identical key)."""
    order, sig, key = topo_order(), {n: i for i, n in enumerate(SIGS_IN)}, 0
    node_of = {}
    for i, (o, t, ins) in enumerate(order):
        sig[o] = NIN + i; node_of[o] = i
        sa, sb = sig[ins[0]], sig[ins[-1]]
        lut = sum(F[t](idx & 1, (idx >> 1) & 1) << idx for idx in range(4))
        if rng and t == "NOT":                       # LUT ignores b -> selB is a don't-care
            sb = rng.randrange(1 << SELW)
        key |= ((sa << (SELW + 4)) | (sb << 4) | lut) << (i * NODEW)
    for i in range(len(order), NN):                  # spare nodes: pure don't-care
        if rng:
            key |= ((rng.randrange(1 << SELW) << (SELW + 4)) | (rng.randrange(1 << SELW) << 4)
                    | rng.randrange(16)) << (i * NODEW)
    for o in range(NOUT):
        key |= sig[OUTS[o]] << (NN * NODEW + o * SELW)
    return key, node_of


def metrics(key):
    mism = bit_errs = 0
    for x in range(1 << NIN):
        d = fabric_eval(key, x) ^ golden(x)
        mism += d != 0
        bit_errs += bin(d).count("1")
    return mism, bit_errs

