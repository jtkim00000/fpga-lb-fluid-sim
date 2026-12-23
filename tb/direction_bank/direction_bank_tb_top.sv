module direction_bank_tb_top;
    timeunit 1ns; 
    timeprecision 1ps;
    
    import uvm_pkg::*;
    import direction_bank_tb_pkg::*;

    bit clk;
    always #10ns clk = ~clk;

    direction_bank_if direction_bank_if0 (clk); // default parameterss
    lbm_direction_banks dut0 (direction_bank_if0.DUT);

    initial begin
        direction_bank_if0.rst = 1'b1;
        direction_bank_if0.read_enable = 1'b0;
        direction_bank_if0.write_enable = 1'b0;
        direction_bank_if0.write_address = '0;
        foreach (direction_bank_if0.write_data[i]) begin
            direction_bank_if0.write_data[i] = '0;
        end
        foreach (direction_bank_if0.read_address[i]) begin
            direction_bank_if0.read_address[i] = '0;
        end

        uvm_config_db#(virtual direction_bank_if.TEST)::set(null, "uvm_test_top.m_top_env.m_agent.m_driver", "vif", direction_bank_if0);

        uvm_config_db#(virtual direction_bank_if.MONITOR)::set(null, "uvm_test_top.m_top_env.m_agent.m_monitor", "vif", direction_bank_if0);

        run_test("direction_bank_test");
    end

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars;
    end

endmodule : direction_bank_tb_top
