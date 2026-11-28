class uc_env extends uvm_env;
  uc_agent      agt;
  uc_scoreboard scb;
  uc_coverage   cov;
  `uvm_component_utils(uc_env)

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    agt = uc_agent::type_id::create("agt", this);
    scb = uc_scoreboard::type_id::create("scb", this);
    cov = uc_coverage::type_id::create("cov", this);
  endfunction

  function void connect_phase(uvm_phase phase);
    agt.mon.ap.connect(scb.analysis_export);
    scb.chk_ap.connect(cov.analysis_export);
  endfunction
endclass

