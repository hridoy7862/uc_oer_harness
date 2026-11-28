// Fabric/key geometry shared by RTL and TB. Keep in sync with scripts/uc_model.py
package uc_params_pkg;
  localparam int NIN     = 7;                 // primary inputs  (s27 1-frame: G0-G3,G5-G7)
  localparam int NOUT    = 4;                 // primary outputs (G17,G10,G11,G13)
  localparam int NN      = 16;                // programmable 2-input LUT nodes
  localparam int TOT     = NIN + NN;          // signals visible to selects
  localparam int SELW    = $clog2(TOT);       // select width
  localparam int NODEW   = 2*SELW + 4;        // [selA | selB | lut[3:0]]
  localparam int KEYW    = NN*NODEW + NOUT*SELW;
  localparam bit CAN_EXH = (NIN <= 20);       // exhaustive equivalence feasible
endpackage

