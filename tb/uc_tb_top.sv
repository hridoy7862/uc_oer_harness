module uc_tb_top;
  import uvm_pkg::*;
  import uc_params_pkg::*;
  import uc_tb_pkg::*;

  logic clk;
  initial clk = 1'b0;
  always #5 clk = ~clk;

  uc_if u_if (.clk(clk));

  uc_fabric dut (
    .x   (u_if.x),
    .key (u_if.key),
    .y   (u_if.y)
  );

  initial begin
    uvm_config_db#(virtual uc_if)::set(null, "*", "vif", u_if);
    run_test("uc_oer_test");
  end
endmodule

