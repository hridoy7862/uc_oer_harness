class uc_driver extends uvm_driver #(uc_txn);
  virtual uc_if vif;
  `uvm_component_utils(uc_driver)

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(virtual uc_if)::get(this, "", "vif", vif))
      `uvm_fatal("NOVIF", "virtual interface not set for uc_driver")
  endfunction

  virtual task run_phase(uvm_phase phase);
    uc_txn t;
    vif.valid  = 1'b0;
    vif.x      = '0;
    vif.key    = '0;
    vif.key_id = '0;
    forever begin
      seq_item_port.try_next_item(t);
      if (t == null) begin
        @(posedge vif.clk);
        vif.valid <= 1'b0;
      end else begin
        @(posedge vif.clk);
        vif.x      <= t.x;
        vif.key    <= t.key;
        vif.key_id <= t.key_id;
        vif.valid  <= 1'b1;
        seq_item_port.item_done();
      end
    end
  endtask
endclass

