`timescale 1ns/1ps

module axi_top;
  import uvm_pkg::*;
  import axi_uvm_pkg::*;
  `include "uvm_macros.svh"

  bit aclk = 0;
  always #5 aclk = ~aclk;

  axi_interface vif(aclk);

  axi4_lite_slave #(.ADDR_WIDTH(12), .DATA_WIDTH(32)) dut (
    .aclk(aclk), .aresetn(vif.aresetn),
    .awaddr(vif.awaddr), .awvalid(vif.awvalid), .awready(vif.awready),
    .wdata(vif.wdata), .wstrb(vif.wstrb), .wvalid(vif.wvalid), .wready(vif.wready),
    .bresp(vif.bresp), .bvalid(vif.bvalid), .bready(vif.bready),
    .araddr(vif.araddr), .arvalid(vif.arvalid), .arready(vif.arready),
    .rdata(vif.rdata), .rresp(vif.rresp), .rvalid(vif.rvalid), .rready(vif.rready)
  );

  initial begin
    vif.aresetn = 1'b0;
    vif.awaddr = '0; vif.awvalid = 0;
    vif.wdata = '0; vif.wstrb = '0; vif.wvalid = 0;
    vif.bready = 0; vif.araddr = '0; vif.arvalid = 0; vif.rready = 0;
    repeat (3) @(posedge aclk);
    @(negedge aclk) vif.aresetn = 1'b1;
  end

  initial begin
    uvm_config_db#(virtual axi_interface)::set(null, "uvm_test_top.env.agent.*", "vif", vif);
    run_test();
  end
endmodule
