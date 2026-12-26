module density_unit (density_unit_if.DUT density_unit_if);

    localparam int ADDR_WIDTH = density_unit_if.ADDR_WIDTH;
    localparam int ADD_LATENCY   = 12;
    localparam int F8_DELAY      = 3 * ADD_LATENCY;  // 36
    localparam int TOTAL_LATENCY = 4 * ADD_LATENCY;  // 48

    logic [63:0] f8_delay [0:F8_DELAY-1];
    logic [ADDR_WIDTH-1:0] address_delay [0:TOTAL_LATENCY-1];

    logic [63:0] sum01;
    logic sum01_valid;
    logic [63:0] sum23;
    logic sum23_valid;
    logic [63:0] sum45;
    logic sum45_valid;
    logic [63:0] sum67;
    logic sum67_valid;

    logic [63:0] sum0123;
    logic sum0123_valid;
    logic [63:0] sum4567;
    logic sum4567_valid;

    logic [63:0] sum01234567;
    logic sum01234567_valid;

    logic rho_valid;

    fp64_add add01 (
        .aclk(density_unit_if.clk),
        .aresetn(~density_unit_if.rst),

        .s_axis_a_tvalid(density_unit_if.in_valid && !density_unit_if.rst),
        .s_axis_a_tdata(density_unit_if.read_data[0]),

        .s_axis_b_tvalid(density_unit_if.in_valid && !density_unit_if.rst),
        .s_axis_b_tdata(density_unit_if.read_data[1]),

        .m_axis_result_tvalid(sum01_valid),
        .m_axis_result_tdata(sum01)
    );

    fp64_add add23 (
        .aclk(density_unit_if.clk),
        .aresetn(~density_unit_if.rst),

        .s_axis_a_tvalid(density_unit_if.in_valid && !density_unit_if.rst),
        .s_axis_a_tdata(density_unit_if.read_data[2]),

        .s_axis_b_tvalid(density_unit_if.in_valid && !density_unit_if.rst),
        .s_axis_b_tdata(density_unit_if.read_data[3]),

        .m_axis_result_tvalid(sum23_valid),
        .m_axis_result_tdata(sum23)
    );

    fp64_add add45 (
        .aclk(density_unit_if.clk),
        .aresetn(~density_unit_if.rst),

        .s_axis_a_tvalid(density_unit_if.in_valid && !density_unit_if.rst),
        .s_axis_a_tdata(density_unit_if.read_data[4]),

        .s_axis_b_tvalid(density_unit_if.in_valid && !density_unit_if.rst),
        .s_axis_b_tdata(density_unit_if.read_data[5]),

        .m_axis_result_tvalid(sum45_valid),
        .m_axis_result_tdata(sum45)
    );

    fp64_add add67 (
        .aclk(density_unit_if.clk),
        .aresetn(~density_unit_if.rst),

        .s_axis_a_tvalid(density_unit_if.in_valid && !density_unit_if.rst),
        .s_axis_a_tdata(density_unit_if.read_data[6]),

        .s_axis_b_tvalid(density_unit_if.in_valid && !density_unit_if.rst),
        .s_axis_b_tdata(density_unit_if.read_data[7]),

        .m_axis_result_tvalid(sum67_valid),
        .m_axis_result_tdata(sum67)
    );

    fp64_add add0123 (
        .aclk(density_unit_if.clk),
        .aresetn(~density_unit_if.rst),

        .s_axis_a_tvalid(sum01_valid),
        .s_axis_a_tdata(sum01),

        .s_axis_b_tvalid(sum23_valid),
        .s_axis_b_tdata(sum23),

        .m_axis_result_tvalid(sum0123_valid),
        .m_axis_result_tdata(sum0123)
    );

    fp64_add add4567 (
        .aclk(density_unit_if.clk),
        .aresetn(~density_unit_if.rst),

        .s_axis_a_tvalid(sum45_valid),
        .s_axis_a_tdata(sum45),

        .s_axis_b_tvalid(sum67_valid),
        .s_axis_b_tdata(sum67),

        .m_axis_result_tvalid(sum4567_valid),
        .m_axis_result_tdata(sum4567)
    );

    fp64_add add01234567 (
        .aclk(density_unit_if.clk),
        .aresetn(~density_unit_if.rst),

        .s_axis_a_tvalid(sum0123_valid),
        .s_axis_a_tdata(sum0123),

        .s_axis_b_tvalid(sum4567_valid),
        .s_axis_b_tdata(sum4567),

        .m_axis_result_tvalid(sum01234567_valid),
        .m_axis_result_tdata(sum01234567)
    );

    fp64_add addrho (
        .aclk(density_unit_if.clk),
        .aresetn(~density_unit_if.rst),

        .s_axis_a_tvalid(sum01234567_valid),
        .s_axis_a_tdata(sum01234567),

        .s_axis_b_tvalid(sum01234567_valid),
        .s_axis_b_tdata(f8_delay[F8_DELAY-1]),

        .m_axis_result_tvalid(rho_valid),
        .m_axis_result_tdata(density_unit_if.rho)
    );

    assign density_unit_if.out_valid = rho_valid && !density_unit_if.rst;
    assign density_unit_if.out_address = address_delay[TOTAL_LATENCY-1];


    always_ff @(posedge density_unit_if.clk) begin
        f8_delay[0] <= density_unit_if.read_data[8];

        for (int i = 1; i < F8_DELAY; i++)
            f8_delay[i] <= f8_delay[i-1];

        address_delay[0] <= density_unit_if.cell_address;

        for (int i = 1; i < TOTAL_LATENCY; i++)
            address_delay[i] <= address_delay[i-1];
    end

endmodule : density_unit