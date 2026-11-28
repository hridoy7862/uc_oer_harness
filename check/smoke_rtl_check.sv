module smoke;
  import uc_params_pkg::*;
  logic [NIN-1:0] x; logic [KEYW-1:0] key; logic [NOUT-1:0] y, g;
  uc_fabric dut(.x(x), .key(key), .y(y));
  function automatic logic [NOUT-1:0] gold(input logic [NIN-1:0] v);
    logic g0,g1,g2,g3,g5,g6,g7,g8,g9,g10,g11,g12,g13,g14,g15,g16,g17;
    {g7,g6,g5,g3,g2,g1,g0} = v;
    g14=~g0; g12=~(g1|g7); g8=g14&g6; g13=~(g2|g12); g15=g12|g8; g16=g3|g8;
    g9=~(g16&g15); g11=~(g5|g9); g10=~(g14|g11); g17=~g11;
    return {g13,g11,g10,g17};
  endfunction
  integer fd, rc, id, mm, be, i; logic [NOUT-1:0] d;
  initial begin
    fd = $fopen("work/keys.hex","r"); id = 0;
    rc = 1; while (rc == 1) begin
      rc = $fscanf(fd, " %h", key); if (rc == 1) begin
      mm = 0; be = 0;
      for (i = 0; i < (1<<NIN); i++) begin
        x = i[NIN-1:0]; #1; d = y ^ gold(x);
        if (d !== 0) mm++; be += $countones(d);
      end
      $display("%0d,%0d,%0d", id, mm, be); id++; end
    end
    $finish;
  end
endmodule

