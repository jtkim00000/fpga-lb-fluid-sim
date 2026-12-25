module density_unit_tb_top;
    timeunit 1ns; 
    timeprecision 1ps;
    
    import uvm_pkg::*;
    import density_unit_tb_pkg::*;

    bit clk;
    always #10ns clk = ~clk;

    density_unit_if #(3, 3) density_unit_if0 (clk);
    density_unit #(.NX(3), .NY(3)) dut0 (
        .clk(clk),
        .rst(density_unit_if0.rst),
        .in_valid(density_unit_if0.in_valid),
        .cell_address(density_unit_if0.cell_address),
        .read_data(density_unit_if0.read_data),
        .out_valid(density_unit_if0.out_valid),
        .out_address(density_unit_if0.out_address),
        .rho(density_unit_if0.rho)
    );

    initial begin
        density_unit_if0.rst = 1'b1;
        density_unit_if0.in_valid = 1'b0;
        density_unit_if0.cell_address = '0;
        
        foreach (density_unit_if0.read_data[i]) begin
            density_unit_if0.read_data[i] = '0;
        end

        uvm_config_db#(virtual density_unit_if #(3, 3).TEST)::set(null, "uvm_test_top.m_top_env.m_agent.m_driver", "vif", density_unit_if0);

        uvm_config_db#(virtual density_unit_if #(3, 3).MONITOR)::set(null, "uvm_test_top.m_top_env.m_agent.m_monitor", "vif", density_unit_if0);

        run_test("density_unit_test");
    end

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(1, density_unit_tb_top.dut0);
    end

endmodule : density_unit_tb_top
