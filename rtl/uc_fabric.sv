// Demo programmable fabric: NN ordered 2-input LUT nodes, any node may read any earlier signal.
// Stand-in for the UC-locked netlist: replace with the real locked design keeping the
// same ports (x, key, y) -- see README.
module uc_fabric
  import uc_params_pkg::*;
(
  input  logic [NIN-1:0]  x,
  input  logic [KEYW-1:0] key,
  output logic [NOUT-1:0] y
);
  always_comb begin : eval
    logic [TOT-1:0]   s;
    logic [NODEW-1:0] fld;
    logic [SELW-1:0]  sa;
    logic [SELW-1:0]  sb;
    logic [SELW-1:0]  so;
    logic             a;
    logic             b;
    logic [3:0]       lut;
    s = '0;
    y = '0;
    s[NIN-1:0] = x;
    for (int i = 0; i < NN; i++) begin
      fld = key[i*NODEW +: NODEW];
      sa  = fld[NODEW-1 -: SELW];
      sb  = fld[4 +: SELW];
      lut = fld[3:0];
      a   = (int'(sa) < (NIN + i)) ? s[sa] : 1'b0;   // forward/invalid select reads 0 (no loops)
      b   = (int'(sb) < (NIN + i)) ? s[sb] : 1'b0;
      s[NIN+i] = lut[{b, a}];
    end
    for (int o = 0; o < NOUT; o++) begin
      so   = key[NN*NODEW + o*SELW +: SELW];
      y[o] = (int'(so) < TOT) ? s[so] : 1'b0;
    end
  end
endmodule

