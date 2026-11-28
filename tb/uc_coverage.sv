class uc_coverage extends uvm_subscriber #(uc_txn);
  logic [NIN-1:0]  x_s;
  logic [NOUT-1:0] yexp_s;
  logic [NOUT-1:0] err_s;
  `uvm_component_utils(uc_coverage)

  covergroup cg_io;
    option.per_instance = 1;
    cp_x   : coverpoint x_s   { option.auto_bin_max = 128; }
    cp_yex : coverpoint yexp_s;
    cp_err : coverpoint err_s { bins none = {0}; bins some = {[1:$]}; }
    x_yex  : cross cp_yex, cp_err;
  endgroup

  function new(string name, uvm_component parent);
    super.new(name, parent);
    cg_io = new();
  endfunction

  // Scoreboard calls this after the reference model has filled y_exp.
  function void write(uc_txn t);
    x_s    = t.x;
    yexp_s = t.y_exp;
    err_s  = t.y_dut ^ t.y_exp;
    cg_io.sample();
  endfunction

  function void report_phase(uvm_phase phase);
    `uvm_info("COV", $sformatf("IO functional coverage = %0.2f%%", cg_io.get_inst_coverage()), UVM_LOW)
  endfunction
endclass

