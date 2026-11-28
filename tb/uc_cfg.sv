class uc_cfg extends uvm_object;
  bit [KEYW-1:0] keys[$];          // keys[0] is the REFERENCE key by convention
  int unsigned   nrand        = 0; // random vectors per key (in addition to exhaustive)
  bit            exhaustive   = 1;
  bit            refcheck     = 1; // key 0 must be equivalent to golden, else harness/flow bug
  string         results_file = "uc_results.csv";

  `uvm_object_utils(uc_cfg)
  function new(string name = "uc_cfg");
    super.new(name);
  endfunction
endclass

