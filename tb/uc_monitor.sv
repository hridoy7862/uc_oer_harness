class uc_monitor extends uvm_monitor;
  virtual uc_if vif;
  uvm_analysis_port #(uc_txn) ap;
  `uvm_component_utils(uc_monitor)

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    ap = new("ap", this);
    if (!uvm_config_db#(virtual uc_if)::get(this, "", "vif", vif))
      `uvm_fatal("NOVIF", "virtual interface not set for uc_monitor")
  endfunction

  virtual task run_phase(uvm_phase phase);
    uc_txn t;
    forever begin
      @(negedge vif.clk);                 // DUT is combinational: settled half a cycle after drive
      if (vif.valid === 1'b1) begin
        t        = uc_txn::type_id::create("mon_t");
        t.x      = vif.x;
        t.key    = vif.key;
        t.key_id = vif.key_id;
        t.y_dut  = vif.y;
        ap.write(t);
      end
    end
  endtask
endclass

