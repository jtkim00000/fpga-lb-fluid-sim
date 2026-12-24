package streaming_engine_tb_pkg;
    timeunit 1ns; 
    timeprecision 1ps;
    
    import uvm_pkg::*;
    `include "uvm_macros.svh"

    `include "streaming_engine_item.svh"
    `include "streaming_engine_sequence.svh"
    `include "streaming_engine_sequencer.svh"
    `include "streaming_engine_driver.svh"
    `include "streaming_engine_monitor.svh"
    `include "streaming_engine_coverage.svh"
    `include "streaming_engine_agent.svh"
    `include "streaming_engine_scoreboard.svh"
    `include "streaming_engine_env.svh"
    `include "streaming_engine_test.svh"

endpackage : streaming_engine_tb_pkg