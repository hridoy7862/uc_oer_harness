// Golden-model base class; swap through the UVM factory for other circuits.
class uc_golden_base extends uvm_object;
  `uvm_object_utils(uc_golden_base)
  function new(string name = "uc_golden_base");
    super.new(name);
  endfunction
  virtual function logic [NOUT-1:0] eval(logic [NIN-1:0] x);
    return '0;
  endfunction
endclass

// ISCAS'89 s27, one combinational frame. x = {G7,G6,G5,G3,G2,G1,G0}, y = {G13,G11,G10,G17}
class uc_golden_s27 extends uc_golden_base;
  `uvm_object_utils(uc_golden_s27)
  function new(string name = "uc_golden_s27");
    super.new(name);
  endfunction
  virtual function logic [NOUT-1:0] eval(logic [NIN-1:0] x);
    logic g0, g1, g2, g3, g5, g6, g7;
    logic g8, g9, g10, g11, g12, g13, g14, g15, g16, g17;
    {g7, g6, g5, g3, g2, g1, g0} = x;
    g14 = ~g0;
    g12 = ~(g1 | g7);
    g8  = g14 & g6;
    g13 = ~(g2 | g12);
    g15 = g12 | g8;
    g16 = g3 | g8;
    g9  = ~(g16 & g15);
    g11 = ~(g5 | g9);
    g10 = ~(g14 | g11);
    g17 = ~g11;
    return {g13, g11, g10, g17};
  endfunction
endclass

