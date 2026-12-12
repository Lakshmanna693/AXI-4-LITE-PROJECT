class axi_coverage extends uvm_subscriber #(axi_transaction);
  `uvm_component_utils(axi_coverage)
  bit do_write, do_read;
  bit [3:0] strb;
  bit [1:0] bresp, rresp;
  covergroup transaction_cg;
    cp_write: coverpoint do_write;
    cp_read: coverpoint do_read;
    cp_strobe: coverpoint strb { bins each_lane[] = {1, 2, 4, 8}; bins all_lanes = {15}; }
    cp_bresp: coverpoint bresp { bins okay = {0}; bins slverr = {2}; }
    cp_rresp: coverpoint rresp { bins okay = {0}; bins slverr = {2}; }
    operation_cross: cross cp_write, cp_read;
  endgroup
  function new(string name = "axi_coverage", uvm_component parent = null);
    super.new(name, parent); transaction_cg = new();
  endfunction
  function void write(axi_transaction t);
    do_write = t.do_write; do_read = t.do_read; strb = t.strb; bresp = t.bresp; rresp = t.rresp;
    transaction_cg.sample();
  endfunction
endclass
