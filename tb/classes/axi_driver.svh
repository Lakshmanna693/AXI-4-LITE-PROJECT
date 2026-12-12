class axi_driver extends uvm_driver #(axi_transaction);
  `uvm_component_utils(axi_driver)
  virtual axi_interface vif;

  function new(string name = "axi_driver", uvm_component parent = null); super.new(name, parent); endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(virtual axi_interface)::get(this, "", "vif", vif))
      `uvm_fatal("NOVIF", "AXI virtual interface was not configured")
  endfunction

  task run_phase(uvm_phase phase);
    axi_transaction tr;
    vif.master_cb.awvalid <= 0; vif.master_cb.wvalid <= 0; vif.master_cb.bready <= 0;
    vif.master_cb.arvalid <= 0; vif.master_cb.rready <= 0;
    forever begin
      seq_item_port.get_next_item(tr);
      if (tr.do_write) drive_write(tr);
      if (tr.do_read) drive_read(tr);
      seq_item_port.item_done();
    end
  endtask

  task drive_write(axi_transaction tr);
    bit aw_done, w_done;
    aw_done = 0; w_done = 0;
    @(vif.master_cb);
    vif.master_cb.awaddr <= tr.addr; vif.master_cb.awvalid <= 1;
    vif.master_cb.wdata <= tr.data; vif.master_cb.wstrb <= tr.strb; vif.master_cb.wvalid <= 1;
    while (!aw_done || !w_done) begin
      @(vif.master_cb);
      if (!aw_done && vif.master_cb.awready) begin vif.master_cb.awvalid <= 0; aw_done = 1; end
      if (!w_done && vif.master_cb.wready) begin vif.master_cb.wvalid <= 0; w_done = 1; end
    end
    vif.master_cb.bready <= 1;
    do @(vif.master_cb); while (!vif.master_cb.bvalid);
    tr.bresp = vif.master_cb.bresp;
    @(vif.master_cb); vif.master_cb.bready <= 0;
  endtask

  task drive_read(axi_transaction tr);
    @(vif.master_cb);
    vif.master_cb.araddr <= tr.addr; vif.master_cb.arvalid <= 1;
    do @(vif.master_cb); while (!vif.master_cb.arready);
    vif.master_cb.arvalid <= 0; vif.master_cb.rready <= 1;
    do @(vif.master_cb); while (!vif.master_cb.rvalid);
    tr.rdata = vif.master_cb.rdata; tr.rresp = vif.master_cb.rresp;
    @(vif.master_cb); vif.master_cb.rready <= 0;
  endtask
endclass
