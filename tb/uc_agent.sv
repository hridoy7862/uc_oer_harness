class uc_agent extends uvm_agent;
  uvm_sequencer #(uc_txn) sqr;
  uc_driver               drv;
  uc_monitor              mon;
  `uvm_component_utils(uc_agent)

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    sqr = uvm_sequencer#(uc_txn)::type_id::create("sqr", this);
    drv = uc_driver::type_id::create("drv", this);
    mon = uc_monitor::type_id::create("mon", this);
  endfunction

  function void connect_phase(uvm_phase phase);
    drv.seq_item_port.connect(sqr.seq_item_export);
  endfunction
endclass

