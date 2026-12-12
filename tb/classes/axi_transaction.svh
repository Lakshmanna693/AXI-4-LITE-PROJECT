class axi_transaction extends uvm_sequence_item;
  rand bit do_write;
  rand bit do_read;
  rand bit [11:0] addr;
  rand bit [31:0] data;
  rand bit [3:0] strb;
  bit [31:0] rdata;
  bit [1:0] bresp, rresp;

  `uvm_object_utils_begin(axi_transaction)
    `uvm_field_int(do_write, UVM_ALL_ON)
    `uvm_field_int(do_read, UVM_ALL_ON)
    `uvm_field_int(addr, UVM_ALL_ON)
    `uvm_field_int(data, UVM_ALL_ON)
    `uvm_field_int(strb, UVM_ALL_ON)
    `uvm_field_int(rdata, UVM_ALL_ON)
    `uvm_field_int(bresp, UVM_ALL_ON)
    `uvm_field_int(rresp, UVM_ALL_ON)
  `uvm_object_utils_end

  constraint c_has_operation { do_write || do_read; }
  constraint c_default_address { soft addr inside {[12'h000:12'h0fc]}; }
  constraint c_default_alignment { soft addr[1:0] == 2'b00; }
  constraint c_default_strobes { soft strb == 4'hf; }

  function new(string name = "axi_transaction"); super.new(name); endfunction
endclass
