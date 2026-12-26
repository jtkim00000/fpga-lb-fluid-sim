module momentum_unit_tb_top;
    timeunit 1ns; 
    timeprecision 1ps;
    
    import uvm_pkg::*;
    import momentum_unit_tb_pkg::*;

    bit clk;
    always #10ns clk = ~clk;

    momentum_unit_if #(3, 3) momentum_unit_if0 (clk);
    momentum_unit #(.NX(3), .NY(3)) dut0 (
        .clk(clk),
        .rst(momentum_unit_if0.rst),
        .in_valid(momentum_unit_if0.in_valid),
        .cell_address(momentum_unit_if0.cell_address),
        .read_data(momentum_unit_if0.read_data),
        .out_valid(momentum_unit_if0.out_valid),
        .out_address(momentum_unit_if0.out_address),
        .momentum_x(momentum_unit_if0.momentum_x),
        .momentum_y(momentum_unit_if0.momentum_y)
    );

    initial begin
        momentum_unit_if0.rst = 1'b1;
        momentum_unit_if0.in_valid = 1'b0;
        momentum_unit_if0.cell_address = '0;
        
        foreach (momentum_unit_if0.read_data[i]) begin
            momentum_unit_if0.read_data[i] = '0;
        end

        uvm_config_db#(virtual momentum_unit_if #(3, 3).TEST)::set(null, "uvm_test_top.m_top_env.m_agent.m_driver", "vif", momentum_unit_if0);

        uvm_config_db#(virtual momentum_unit_if #(3, 3).MONITOR)::set(null, "uvm_test_top.m_top_env.m_agent.m_monitor", "vif", momentum_unit_if0);

        run_test("momentum_unit_test");
    end

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(1, momentum_unit_tb_top.dut0);
    end

endmodule : momentum_unit_tb_top
