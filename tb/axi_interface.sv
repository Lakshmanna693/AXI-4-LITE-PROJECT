interface axi_interface(input logic aclk);
  logic aresetn;
  logic [11:0] awaddr;
  logic awvalid, awready;
  logic [31:0] wdata;
  logic [3:0] wstrb;
  logic wvalid, wready;
  logic [1:0] bresp;
  logic bvalid, bready;
  logic [11:0] araddr;
  logic arvalid, arready;
  logic [31:0] rdata;
  logic [1:0] rresp;
  logic rvalid, rready;

  clocking master_cb @(posedge aclk);
    default input #1step output #1step;
    output awaddr, awvalid, wdata, wstrb, wvalid, bready;
    output araddr, arvalid, rready;
    input aresetn, awready, wready, bresp, bvalid;
    input arready, rdata, rresp, rvalid;
  endclocking

  clocking monitor_cb @(posedge aclk);
    default input #1step;
    input aresetn, awaddr, awvalid, awready, wdata, wstrb, wvalid, wready;
    input bresp, bvalid, bready, araddr, arvalid, arready;
    input rdata, rresp, rvalid, rready;
  endclocking
endinterface
