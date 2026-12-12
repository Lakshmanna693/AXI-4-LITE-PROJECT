if {![info exists env(UVM_HOME)]} {
  puts stderr "Set UVM_HOME to a UVM source directory before compiling."
  quit -code 2
}

if {$argc > 0} {
  set test_name [lindex $argv 0]
} else {
  set test_name "axi_base_test"
}

if {[file exists work]} { vdel -lib work -all }
vlib work
vlog -sv +incdir+$env(UVM_HOME)/src +incdir+tb rtl/axi4_lite_slave.sv
vlog -sv +incdir+$env(UVM_HOME)/src +incdir+tb tb/axi_uvm_pkg.sv
vlog -sv +incdir+$env(UVM_HOME)/src +incdir+tb tb/axi_top.sv
vsim -c -coverage work.axi_top +UVM_TESTNAME=$test_name
run -all
coverage save coverage.ucdb
quit -f
