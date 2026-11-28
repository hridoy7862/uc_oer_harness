// Fixed-width interface, no clocking block (XSIM-friendly)
interface uc_if (input logic clk);
  import uc_params_pkg::*;
  logic              valid;
  logic [NIN-1:0]    x;
  logic [KEYW-1:0]   key;
  logic [31:0]       key_id;   // side-band tag: which candidate key is applied
  logic [NOUT-1:0]   y;
endinterface

