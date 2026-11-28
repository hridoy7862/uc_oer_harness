class uc_txn extends uvm_sequence_item;
  rand bit [NIN-1:0]   x;
  bit [KEYW-1:0]       key;
  int unsigned         key_id;
  logic [NOUT-1:0]     y_dut;
  logic [NOUT-1:0]     y_exp;

  `uvm_object_utils(uc_txn)
  function new(string name = "uc_txn");
    super.new(name);
  endfunction

  virtual function string convert2string();
    return $sformatf("key_id=%0d x=%b y_dut=%b y_exp=%b", key_id, x, y_dut, y_exp);
  endfunction
endclass

