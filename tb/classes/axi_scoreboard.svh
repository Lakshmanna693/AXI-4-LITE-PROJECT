class axi_scoreboard extends uvm_scoreboard;
  `uvm_component_utils(axi_scoreboard)
  uvm_tlm_analysis_fifo #(axi_transaction) fifo;
  bit [31:0] model [0:1023];
  int unsigned checked_reads, checked_writes, errors;

  function new(string name = "axi_scoreboard", uvm_component parent = null); super.new(name, parent); endfunction
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    fifo = new("fifo", this);
    foreach (model[i]) model[i] = '0;
  endfunction
  task run_phase(uvm_phase phase);
    axi_transaction tr;
    forever begin
      fifo.get(tr);
      if (tr.do_write) begin
        if (tr.addr[1:0] != 0) begin
          if (tr.bresp !== 2'b10) begin errors++; `uvm_error("SCOREBOARD", $sformatf("Expected SLVERR on write at %03h, got %b", tr.addr, tr.bresp)) end
        end else if (tr.bresp !== 2'b00) begin
          errors++; `uvm_error("SCOREBOARD", $sformatf("Expected OKAY on write at %03h, got %b", tr.addr, tr.bresp))
        end else begin
          for (int lane = 0; lane < 4; lane++) if (tr.strb[lane]) model[tr.addr >> 2][lane*8 +: 8] = tr.data[lane*8 +: 8];
          checked_writes++;
        end
      end
      if (tr.do_read) begin
        if (tr.addr[1:0] != 0) begin
          if (tr.rresp !== 2'b10) begin errors++; `uvm_error("SCOREBOARD", $sformatf("Expected SLVERR on read at %03h, got %b", tr.addr, tr.rresp)) end
        end else if (tr.rresp !== 2'b00 || tr.rdata !== model[tr.addr >> 2]) begin
          errors++; `uvm_error("SCOREBOARD", $sformatf("Read mismatch at %03h: expected %08h/OKAY, got %08h/%b", tr.addr, model[tr.addr >> 2], tr.rdata, tr.rresp))
        end else checked_reads++;
      end
    end
  endtask
  function void report_phase(uvm_phase phase);
    super.report_phase(phase);
    `uvm_info("SCOREBOARD", $sformatf("checked_reads=%0d checked_writes=%0d errors=%0d", checked_reads, checked_writes, errors), UVM_LOW)
    if (errors != 0) `uvm_error("SCOREBOARD", "Scoreboard recorded errors")
  endfunction
endclass
