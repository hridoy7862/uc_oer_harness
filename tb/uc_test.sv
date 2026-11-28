class uc_oer_test extends uvm_test;
  uc_env env;
  uc_cfg cfg;
  `uvm_component_utils(uc_oer_test)

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    string           keyfile;
    int              fd, rc, tmp;
    logic [KEYW-1:0] k;
    super.build_phase(phase);

    // swap in the s27 golden model through the factory (override for other circuits)
    uc_golden_base::type_id::set_type_override(uc_golden_s27::get_type());

    cfg = uc_cfg::type_id::create("cfg");
    if ($value$plusargs("NRAND=%d", tmp))      cfg.nrand = tmp;
    if ($value$plusargs("EXHAUSTIVE=%d", tmp)) cfg.exhaustive = (tmp != 0);
    if ($value$plusargs("REFCHECK=%d", tmp))   cfg.refcheck = (tmp != 0);
    void'($value$plusargs("RESULTS=%s", cfg.results_file));
    if (!$value$plusargs("KEYFILE=%s", keyfile)) keyfile = "work/keys.hex";

    fd = $fopen(keyfile, "r");
    if (fd == 0) `uvm_fatal("KEYFILE", $sformatf("cannot open key file '%s'", keyfile))
    forever begin
      rc = $fscanf(fd, " %h", k);
      if (rc != 1) break;
      cfg.keys.push_back(k);
    end
    $fclose(fd);
    if (cfg.keys.size() == 0) `uvm_fatal("KEYFILE", "no keys read")
    `uvm_info("TEST", $sformatf("loaded %0d keys (KEYW=%0d) from %s; exhaustive=%0d nrand=%0d",
              cfg.keys.size(), KEYW, keyfile, cfg.exhaustive && CAN_EXH, cfg.nrand), UVM_NONE)

    uvm_config_db#(uc_cfg)::set(this, "env.*", "cfg", cfg);
    env = uc_env::type_id::create("env", this);
  endfunction

  virtual task run_phase(uvm_phase phase);
    uc_key_seq seq;
    phase.raise_objection(this);
    foreach (cfg.keys[i]) begin
      seq            = uc_key_seq::type_id::create($sformatf("seq_k%0d", i));
      seq.key        = cfg.keys[i];
      seq.key_id     = i;
      seq.exhaustive = cfg.exhaustive;
      seq.nrand      = cfg.nrand;
      seq.start(env.agt.sqr);
    end
    #200ns;   // drain: driver -> DUT -> monitor -> scoreboard pipeline
    phase.drop_objection(this);
  endtask
endclass

