module streaming_engine_tb_top;
    timeunit 1ns; 
    timeprecision 1ps;
    
    import uvm_pkg::*;
    import streaming_engine_tb_pkg::*;

    bit clk;
    always #10ns clk = ~clk;

    streaming_engine_if #(3, 3, 64) streaming_engine_if0 (clk);
    streaming_engine dut0 (streaming_engine_if0.DUT);

    initial begin
        streaming_engine_if0.rst = 1'b1;
        streaming_engine_if0.dest_address = '0;
        streaming_engine_if0.read_valid = 1'b0;
        streaming_engine_if0.request_valid = 1'b0;
        
        foreach (streaming_engine_if0.read_data[i]) begin
            streaming_engine_if0.read_data[i] = '0;
        end

        uvm_config_db#(virtual streaming_engine_if #(3, 3, 64).TEST)::set(null, "uvm_test_top.m_top_env.m_agent.m_driver", "vif", streaming_engine_if0);

        uvm_config_db#(virtual streaming_engine_if #(3, 3, 64).MONITOR)::set(null, "uvm_test_top.m_top_env.m_agent.m_monitor", "vif", streaming_engine_if0);

        run_test("streaming_engine_test");
    end

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars;
    end

endmodule : streaming_engine_tb_top
