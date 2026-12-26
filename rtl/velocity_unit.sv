module velocity_unit (velocity_unit_if.DUT velocity_unit_if);

    localparam int TOTAL_LATENCY = 57;

    logic [velocity_unit_if.ADDR_WIDTH-1:0] address_delay [0:TOTAL_LATENCY-1];

    logic out_valid_x, out_valid_y;

    logic operands_valid;

    assign operands_valid = velocity_unit_if.rho_valid && velocity_unit_if.momentum_valid && !velocity_unit_if.rst;

    fp64_div vx_div (
        .aclk(velocity_unit_if.clk),
        .aresetn(~velocity_unit_if.rst),

        .s_axis_a_tvalid(operands_valid),
        .s_axis_a_tdata(velocity_unit_if.momentum_x),

        .s_axis_b_tvalid(operands_valid),
        .s_axis_b_tdata(velocity_unit_if.rho),

        .m_axis_result_tvalid(out_valid_x),
        .m_axis_result_tdata(velocity_unit_if.velocity_x)
    );

    fp64_div vy_div (
        .aclk(velocity_unit_if.clk),
        .aresetn(~velocity_unit_if.rst),

        .s_axis_a_tvalid(operands_valid),
        .s_axis_a_tdata(velocity_unit_if.momentum_y),

        .s_axis_b_tvalid(operands_valid),
        .s_axis_b_tdata(velocity_unit_if.rho),

        .m_axis_result_tvalid(out_valid_y),
        .m_axis_result_tdata(velocity_unit_if.velocity_y)
    );

    assign velocity_unit_if.out_valid = out_valid_y && out_valid_x && !velocity_unit_if.rst;
    assign velocity_unit_if.out_address = address_delay[TOTAL_LATENCY-1];

    always_ff @(posedge velocity_unit_if.clk) begin
        address_delay[0] <= velocity_unit_if.cell_address;

        for (int i = 1; i < TOTAL_LATENCY; i++)
            address_delay[i] <= address_delay[i-1];
    end


endmodule : velocity_unit