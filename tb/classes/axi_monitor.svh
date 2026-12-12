class axi_monitor extends uvm_monitor;
  `uvm_component_utils(axi_monitor)
  virtual axi_interface vif;
  uvm_analysis_port #(axi_transaction) ap;

  function new(string name = "axi_monitor", uvm_component parent = null); super.new(name, parent); endfunction
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    ap = new("ap", this);
    if (!uvm_config_db#(virtual axi_interface)::get(this, "", "vif", vif))
      `uvm_fatal("NOVIF", "AXI virtual interface was not configured")
  endfunction

  task run_phase(uvm_phase phase);
    fork monitor_write(); monitor_read(); join
  endtask

  task monitor_write();
    bit have_aw, have_w;
    bit [11:0] addr;
    bit [31:0] data;
    bit [3:0] strb;
    axi_transaction tr;
    forever begin
      have_aw = 0; have_w = 0;
      do begin
        @(vif.monitor_cb);
        if (vif.monitor_cb.awvalid && vif.monitor_cb.awready) begin addr = vif.monitor_cb.awaddr; have_aw = 1; end
        if (vif.monitor_cb.wvalid && vif.monitor_cb.wready) begin data = vif.monitor_cb.wdata; strb = vif.monitor_cb.wstrb; have_w = 1; end
      end while (!have_aw || !have_w);
      do @(vif.monitor_cb); while (!(vif.monitor_cb.bvalid && vif.monitor_cb.bready));
      tr = axi_transaction::type_id::create("write_observation");
      tr.do_write = 1; tr.do_read = 0; tr.addr = addr; tr.data = data; tr.strb = strb; tr.bresp = vif.monitor_cb.bresp;
      ap.write(tr);
    end
  endtask

  task monitor_read();
    axi_transaction tr;
    bit [11:0] addr;
    forever begin
      do @(vif.monitor_cb); while (!(vif.monitor_cb.arvalid && vif.monitor_cb.arready));
      addr = vif.monitor_cb.araddr;
      do @(vif.monitor_cb); while (!(vif.monitor_cb.rvalid && vif.monitor_cb.rready));
      tr = axi_transaction::type_id::create("read_observation");
      tr.do_write = 0; tr.do_read = 1; tr.addr = addr; tr.rdata = vif.monitor_cb.rdata; tr.rresp = vif.monitor_cb.rresp;
      ap.write(tr);
    end
  endtask
endclass
