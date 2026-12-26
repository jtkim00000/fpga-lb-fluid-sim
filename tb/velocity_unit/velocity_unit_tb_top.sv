module velocity_unit_tb_top;
    timeunit 1ns; 
    timeprecision 1ps;
    
    import uvm_pkg::*;
    import velocity_unit_tb_pkg::*;

    bit clk;
    always #10ns clk = ~clk;

    velocity_unit_if #(3, 3) velocity_unit_if0 (clk);
    velocity_unit dut0 (velocity_unit_if0.DUT);

    initial begin
        velocity_unit_if0.rst = 1'b1;
        velocity_unit_if0.rho_valid = 1'b0;
        velocity_unit_if0.momentum_valid = 1'b0;
        velocity_unit_if0.cell_address = '0;
        velocity_unit_if0.rho = 64'd0;
        velocity_unit_if0.momentum_x = 64'd0;
        velocity_unit_if0.momentum_y = 64'd0;

        uvm_config_db#(virtual velocity_unit_if #(3, 3).TEST)::set(null, "uvm_test_top.m_top_env.m_agent.m_driver", "vif", velocity_unit_if0);

        uvm_config_db#(virtual velocity_unit_if #(3, 3).MONITOR)::set(null, "uvm_test_top.m_top_env.m_agent.m_monitor", "vif", velocity_unit_if0);

        run_test("velocity_unit_test");
    end

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(1, velocity_unit_tb_top.dut0);
    end

endmodule : velocity_unit_tb_top
