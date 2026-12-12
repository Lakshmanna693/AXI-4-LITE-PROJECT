module axi4_lite_slave #(
  parameter int ADDR_WIDTH = 12,
  parameter int DATA_WIDTH = 32
) (
  input  logic                   aclk,
  input  logic                   aresetn,
  input  logic [ADDR_WIDTH-1:0]  awaddr,
  input  logic                   awvalid,
  output logic                   awready,
  input  logic [DATA_WIDTH-1:0]  wdata,
  input  logic [DATA_WIDTH/8-1:0] wstrb,
  input  logic                   wvalid,
  output logic                   wready,
  output logic [1:0]             bresp,
  output logic                   bvalid,
  input  logic                   bready,
  input  logic [ADDR_WIDTH-1:0]  araddr,
  input  logic                   arvalid,
  output logic                   arready,
  output logic [DATA_WIDTH-1:0]  rdata,
  output logic [1:0]             rresp,
  output logic                   rvalid,
  input  logic                   rready
);
  localparam int WORD_BYTES = DATA_WIDTH / 8;
  localparam int MEM_DEPTH = 4096 / WORD_BYTES;
  localparam logic [1:0] RESP_OKAY = 2'b00;
  localparam logic [1:0] RESP_SLVERR = 2'b10;

  logic [DATA_WIDTH-1:0] memory [0:MEM_DEPTH-1];
  logic aw_pending, w_pending;
  logic [ADDR_WIDTH-1:0] awaddr_q;
  logic [DATA_WIDTH-1:0] wdata_q;
  logic [WORD_BYTES-1:0] wstrb_q;
  logic aw_hs, w_hs, have_aw, have_w;
  logic [ADDR_WIDTH-1:0] effective_awaddr;
  logic [DATA_WIDTH-1:0] effective_wdata;
  logic [WORD_BYTES-1:0] effective_wstrb;
  integer i;

  assign awready = aresetn && !aw_pending && !bvalid;
  assign wready  = aresetn && !w_pending && !bvalid;
  assign arready = aresetn && !rvalid;
  assign aw_hs = awvalid && awready;
  assign w_hs = wvalid && wready;
  assign have_aw = aw_pending || aw_hs;
  assign have_w = w_pending || w_hs;
  assign effective_awaddr = aw_pending ? awaddr_q : awaddr;
  assign effective_wdata = w_pending ? wdata_q : wdata;
  assign effective_wstrb = w_pending ? wstrb_q : wstrb;

  always_ff @(posedge aclk or negedge aresetn) begin
    if (!aresetn) begin
      aw_pending <= 1'b0;
      w_pending <= 1'b0;
      awaddr_q <= '0;
      wdata_q <= '0;
      wstrb_q <= '0;
      bvalid <= 1'b0;
      bresp <= RESP_OKAY;
      for (i = 0; i < MEM_DEPTH; i++) memory[i] <= '0;
    end else begin
      if (bvalid && bready) bvalid <= 1'b0;

      if (aw_hs) begin
        awaddr_q <= awaddr;
        aw_pending <= 1'b1;
      end
      if (w_hs) begin
        wdata_q <= wdata;
        wstrb_q <= wstrb;
        w_pending <= 1'b1;
      end

      if (have_aw && have_w && !bvalid) begin
        aw_pending <= 1'b0;
        w_pending <= 1'b0;
        bvalid <= 1'b1;
        if ((effective_awaddr % WORD_BYTES) != 0) begin
          bresp <= RESP_SLVERR;
        end else begin
          bresp <= RESP_OKAY;
          for (int lane = 0; lane < WORD_BYTES; lane++) begin
            if (effective_wstrb[lane])
              memory[effective_awaddr / WORD_BYTES][lane*8 +: 8] <= effective_wdata[lane*8 +: 8];
          end
        end
      end
    end
  end

  always_ff @(posedge aclk or negedge aresetn) begin
    if (!aresetn) begin
      rdata <= '0;
      rresp <= RESP_OKAY;
      rvalid <= 1'b0;
    end else begin
      if (rvalid && rready) rvalid <= 1'b0;
      if (arvalid && arready) begin
        rvalid <= 1'b1;
        if ((araddr % WORD_BYTES) != 0) begin
          rdata <= '0;
          rresp <= RESP_SLVERR;
        end else begin
          rdata <= memory[araddr / WORD_BYTES];
          rresp <= RESP_OKAY;
        end
      end
    end
  end

`ifdef SIMULATION
  property p_awvalid_held;
    @(posedge aclk) disable iff (!aresetn) awvalid && !awready |=> awvalid;
  endproperty
  assert property (p_awvalid_held);

  property p_wvalid_held;
    @(posedge aclk) disable iff (!aresetn) wvalid && !wready |=> wvalid;
  endproperty
  assert property (p_wvalid_held);

  property p_bvalid_held;
    @(posedge aclk) disable iff (!aresetn) bvalid && !bready |=> bvalid;
  endproperty
  assert property (p_bvalid_held);

  property p_rvalid_held;
    @(posedge aclk) disable iff (!aresetn) rvalid && !rready |=> rvalid;
  endproperty
  assert property (p_rvalid_held);
`endif
endmodule
