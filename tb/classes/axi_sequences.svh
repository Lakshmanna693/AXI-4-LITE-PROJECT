class axi_sequence extends uvm_sequence #(axi_transaction);
  `uvm_object_utils(axi_sequence)
  int unsigned count = 10;
  function new(string name = "axi_sequence"); super.new(name); endfunction
endclass

class axi_write_sequence extends axi_sequence;
  `uvm_object_utils(axi_write_sequence)
  function new(string name = "axi_write_sequence"); super.new(name); endfunction
  task body();
    repeat (count) begin
      req = axi_transaction::type_id::create("req");
      start_item(req);
      if (!req.randomize() with { do_write == 1; do_read == 0; }) `uvm_fatal("RAND", "write randomization failed")
      finish_item(req);
    end
  endtask
endclass

class axi_read_sequence extends axi_sequence;
  `uvm_object_utils(axi_read_sequence)
  function new(string name = "axi_read_sequence"); super.new(name); endfunction
  task body();
    repeat (count) begin
      req = axi_transaction::type_id::create("req");
      start_item(req);
      if (!req.randomize() with { do_write == 0; do_read == 1; }) `uvm_fatal("RAND", "read randomization failed")
      finish_item(req);
    end
  endtask
endclass

class axi_read_write_sequence extends axi_sequence;
  `uvm_object_utils(axi_read_write_sequence)
  function new(string name = "axi_read_write_sequence"); super.new(name); endfunction
  task body();
    repeat (count) begin
      req = axi_transaction::type_id::create("req");
      start_item(req);
      if (!req.randomize() with { do_write == 1; do_read == 1; }) `uvm_fatal("RAND", "read/write randomization failed")
      finish_item(req);
    end
  endtask
endclass

class axi_slverr_write_sequence extends axi_sequence;
  `uvm_object_utils(axi_slverr_write_sequence)
  function new(string name = "axi_slverr_write_sequence"); super.new(name); endfunction
  task body();
    repeat (count) begin
      req = axi_transaction::type_id::create("req");
      start_item(req);
      if (!req.randomize() with { do_write == 1; do_read == 0; addr[1:0] == 2'b10; }) `uvm_fatal("RAND", "error-write randomization failed")
      finish_item(req);
    end
  endtask
endclass

class axi_slverr_read_sequence extends axi_sequence;
  `uvm_object_utils(axi_slverr_read_sequence)
  function new(string name = "axi_slverr_read_sequence"); super.new(name); endfunction
  task body();
    repeat (count) begin
      req = axi_transaction::type_id::create("req");
      start_item(req);
      if (!req.randomize() with { do_write == 0; do_read == 1; addr[1:0] == 2'b10; }) `uvm_fatal("RAND", "error-read randomization failed")
      finish_item(req);
    end
  endtask
endclass
