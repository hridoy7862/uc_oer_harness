class uc_key_stats;
  int unsigned   key_id;
  bit [KEYW-1:0] key;
  longint unsigned vectors  = 0;
  longint unsigned mism_vec = 0;
  longint unsigned bit_errs = 0;
  longint unsigned x_count  = 0;
  longint unsigned out_err[NOUT];
  function new(int unsigned id, bit [KEYW-1:0] k);
    key_id = id;
    key    = k;
    foreach (out_err[o]) out_err[o] = 0;
  endfunction
endclass

// Parallel reference-model thread and checker thread (mailbox-connected)
class uc_scoreboard extends uvm_scoreboard;
  uvm_analysis_imp #(uc_txn, uc_scoreboard) analysis_export;
  uvm_analysis_port #(uc_txn)               chk_ap;   // checked txns -> coverage
  uc_cfg            cfg;
  uc_golden_base    golden;
  uc_key_stats      stats[int unsigned];
  mailbox #(uc_txn) mon_mb;
  mailbox #(uc_txn) exp_mb;

  `uvm_component_utils(uc_scoreboard)

  function new(string name, uvm_component parent);
    super.new(name, parent);
    mon_mb = new();
    exp_mb = new();
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    analysis_export = new("analysis_export", this);
    chk_ap          = new("chk_ap", this);
    if (!uvm_config_db#(uc_cfg)::get(this, "", "cfg", cfg))
      `uvm_fatal("NOCFG", "uc_cfg not set for scoreboard")
    golden = uc_golden_base::type_id::create("golden");
  endfunction

  function void write(uc_txn t);
    void'(mon_mb.try_put(t));
  endfunction

  virtual task run_phase(uvm_phase phase);
    fork
      ref_model_thread();
      checker_thread();
    join_none
  endtask

  task ref_model_thread();
    uc_txn t;
    forever begin
      mon_mb.get(t);
      t.y_exp = golden.eval(t.x);
      exp_mb.put(t);
    end
  endtask

  task checker_thread();
    uc_txn           t;
    uc_key_stats     s;
    logic [NOUT-1:0] diff;
    forever begin
      exp_mb.get(t);
      if (!stats.exists(t.key_id)) stats[t.key_id] = new(t.key_id, t.key);
      s = stats[t.key_id];
      s.vectors++;
      if ($isunknown(t.y_dut)) begin
        s.x_count++;
        s.mism_vec++;
        s.bit_errs += NOUT;
        foreach (s.out_err[o]) s.out_err[o]++;
      end else begin
        diff = t.y_dut ^ t.y_exp;
        if (|diff) begin
          s.mism_vec++;
          s.bit_errs += $countones(diff);
          foreach (s.out_err[o]) if (diff[o]) s.out_err[o]++;
        end
      end
      chk_ap.write(t);
    end
  endtask

  function void report_phase(uvm_phase phase);
    int          fd;
    string       hdr, line, verdict;
    bit          exh;
    int          key_bit_errs;
    real         oer, hd, kacc;
    uc_key_stats s;

    exh = cfg.exhaustive && CAN_EXH;
    fd  = $fopen(cfg.results_file, "w");
    hdr = "key_id,vectors,mism_vec,bit_errs,key_bit_errs,x_count,exhaustive,verdict";
    for (int o = 0; o < NOUT; o++) hdr = {hdr, $sformatf(",out_err%0d", o)};
    if (fd != 0) $fdisplay(fd, "%s", hdr);

    `uvm_info("UCSCB", "=============== UC KEY EVALUATION (functional vs bit-accuracy) ===============", UVM_NONE)
    `uvm_info("UCSCB", " id   vectors  mism_vec       OER       HD   key_bit_acc  verdict", UVM_NONE)
    if (stats.size() != cfg.keys.size())
      `uvm_error("UCSCB", $sformatf("%0d keys loaded but %0d keys observed", cfg.keys.size(), stats.size()))

    foreach (stats[i]) begin
      s            = stats[i];
      key_bit_errs = $countones(s.key ^ cfg.keys[0]);
      oer          = (s.vectors == 0) ? 0.0 : real'(s.mism_vec) / real'(s.vectors);
      hd           = (s.vectors == 0) ? 0.0 : real'(s.bit_errs) / (real'(s.vectors) * NOUT);
      kacc         = 1.0 - real'(key_bit_errs) / real'(KEYW);
      if (s.mism_vec != 0)  verdict = "NOT_EQUIVALENT";
      else if (exh)         verdict = "EQUIVALENT_EXHAUSTIVE";
      else                  verdict = "NO_MISMATCH_RANDOM";
      `uvm_info("UCSCB", $sformatf("%3d %9d %9d  %8.6f %8.6f   %8.4f    %s",
                i, s.vectors, s.mism_vec, oer, hd, kacc, verdict), UVM_NONE)
      line = $sformatf("%0d,%0d,%0d,%0d,%0d,%0d,%0d,%s", i, s.vectors, s.mism_vec, s.bit_errs,
                       key_bit_errs, s.x_count, exh, verdict);
      for (int o = 0; o < NOUT; o++) line = {line, $sformatf(",%0d", s.out_err[o])};
      if (fd != 0) $fdisplay(fd, "%s", line);
      if (i == 0 && cfg.refcheck && (s.mism_vec != 0 || s.x_count != 0))
        `uvm_error("REFKEY", "reference key (id 0) is NOT equivalent to the golden model: flow/harness bug")
      if (s.x_count != 0 && i != 0)
        `uvm_warning("XOUT", $sformatf("key %0d produced %0d vectors with X/Z outputs", i, s.x_count))
      if (!exh && s.mism_vec == 0 && s.vectors != 0)
        `uvm_info("UCSCB", $sformatf("   key %0d: 95%% upper bound on OER ~ %0.2e (rule of three)", i, 3.0/real'(s.vectors)), UVM_NONE)
    end
    if (fd != 0) $fclose(fd);
    `uvm_info("UCSCB", $sformatf("results written to %s", cfg.results_file), UVM_NONE)
  endfunction
endclass

