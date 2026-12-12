class axi_base_test extends uvm_test;
  `uvm_component_utils(axi_base_test)
  axi_env env;
  function new(string name = "axi_base_test", uvm_component parent = null); super.new(name, parent); endfunction
  function void build_phase(uvm_phase phase);
    super.build_phase(phase); env = axi_env::type_id::create("env", this);
  endfunction
  function void end_of_elaboration_phase(uvm_phase phase);
    super.end_of_elaboration_phase(phase);
    phase.phase_done.set_drain_time(this, 100ns);
  endfunction
  task run_one(axi_sequence seq);
    seq.count = 10;
    seq.start(env.agent.sequencer);
  endtask
  task run_phase(uvm_phase phase);
    phase.raise_objection(this);
    run_one(axi_write_sequence::type_id::create("write_seq"));
    run_one(axi_read_sequence::type_id::create("read_seq"));
    run_one(axi_read_write_sequence::type_id::create("read_write_seq"));
    run_one(axi_slverr_write_sequence::type_id::create("slverr_write_seq"));
    run_one(axi_slverr_read_sequence::type_id::create("slverr_read_seq"));
    phase.drop_objection(this);
  endtask
endclass

class axi_write_test extends axi_base_test;
  `uvm_component_utils(axi_write_test)
  function new(string name = "axi_write_test", uvm_component parent = null); super.new(name, parent); endfunction
  task run_phase(uvm_phase phase); phase.raise_objection(this); run_one(axi_write_sequence::type_id::create("write_seq")); phase.drop_objection(this); endtask
endclass

class axi_read_test extends axi_base_test;
  `uvm_component_utils(axi_read_test)
  function new(string name = "axi_read_test", uvm_component parent = null); super.new(name, parent); endfunction
  task run_phase(uvm_phase phase); phase.raise_objection(this); run_one(axi_read_sequence::type_id::create("read_seq")); phase.drop_objection(this); endtask
endclass

class axi_read_write_test extends axi_base_test;
  `uvm_component_utils(axi_read_write_test)
  function new(string name = "axi_read_write_test", uvm_component parent = null); super.new(name, parent); endfunction
  task run_phase(uvm_phase phase); phase.raise_objection(this); run_one(axi_read_write_sequence::type_id::create("read_write_seq")); phase.drop_objection(this); endtask
endclass

class axi_slverr_write_test extends axi_base_test;
  `uvm_component_utils(axi_slverr_write_test)
  function new(string name = "axi_slverr_write_test", uvm_component parent = null); super.new(name, parent); endfunction
  task run_phase(uvm_phase phase); phase.raise_objection(this); run_one(axi_slverr_write_sequence::type_id::create("slverr_write_seq")); phase.drop_objection(this); endtask
endclass

class axi_slverr_read_test extends axi_base_test;
  `uvm_component_utils(axi_slverr_read_test)
  function new(string name = "axi_slverr_read_test", uvm_component parent = null); super.new(name, parent); endfunction
  task run_phase(uvm_phase phase); phase.raise_objection(this); run_one(axi_slverr_read_sequence::type_id::create("slverr_read_seq")); phase.drop_objection(this); endtask
endclass
