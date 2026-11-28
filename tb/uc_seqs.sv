class uc_key_seq extends uvm_sequence #(uc_txn);
  bit [KEYW-1:0] key;
  int unsigned   key_id;
  bit            exhaustive = 1;
  int unsigned   nrand      = 0;

  `uvm_object_utils(uc_key_seq)
  function new(string name = "uc_key_seq");
    super.new(name);
  endfunction

  virtual task body();
    uc_txn t;
    if (exhaustive && CAN_EXH) begin
      for (int unsigned v = 0; v < (1 << NIN); v++) begin
        t = uc_txn::type_id::create("t");
        start_item(t);
        t.x      = v[NIN-1:0];
        t.key    = key;
        t.key_id = key_id;
        finish_item(t);
      end
    end
    repeat (nrand) begin
      t = uc_txn::type_id::create("t");
      start_item(t);
      if (!t.randomize()) `uvm_fatal("SEQ", "randomize failed")
      t.key    = key;
      t.key_id = key_id;
      finish_item(t);
    end
  endtask
endclass

