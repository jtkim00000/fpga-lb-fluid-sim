module momentum_unit (momentum_unit_if.DUT momentum_unit_if);

    localparam int ADDR_WIDTH = momentum_unit_if.ADDR_WIDTH;
    localparam int ADD_LATENCY = 12;
    localparam int SUB_LATENCY = 12;
    localparam int F_DELAY = ADD_LATENCY; 
    localparam int TOTAL_LATENCY = 2 * ADD_LATENCY + SUB_LATENCY;

    logic [63:0] f8_delay [0:F_DELAY-1];
    logic [63:0] f4_delay [0:F_DELAY-1];
    logic [ADDR_WIDTH-1:0] address_delay [0:TOTAL_LATENCY-1];

    logic [63:0] sum23;
    logic sum23_valid;
    logic [63:0] sum234;
    logic sum234_valid;

    logic [63:0] sum67;
    logic sum67_valid;
    logic [63:0] sum678;
    logic sum678_valid;

    logic [63:0] sum12;
    logic sum12_valid;
    logic [63:0] sum128;
    logic sum128_valid;

    logic [63:0] sum56;
    logic sum56_valid;
    logic [63:0] sum564;
    logic sum564_valid;

    logic momentum_x_valid;
    logic momentum_y_valid;

    fp64_add add23 (
        .aclk(momentum_unit_if.clk),
        .aresetn(~momentum_unit_if.rst),

        .s_axis_a_tvalid(momentum_unit_if.in_valid && !momentum_unit_if.rst),
        .s_axis_a_tdata(momentum_unit_if.read_data[2]),

        .s_axis_b_tvalid(momentum_unit_if.in_valid && !momentum_unit_if.rst),
        .s_axis_b_tdata(momentum_unit_if.read_data[3]),

        .m_axis_result_tvalid(sum23_valid),
        .m_axis_result_tdata(sum23)
    );

    fp64_add add234 (
        .aclk(momentum_unit_if.clk),
        .aresetn(~momentum_unit_if.rst),

        .s_axis_a_tvalid(sum23_valid),
        .s_axis_a_tdata(sum23),

        .s_axis_b_tvalid(sum23_valid),
        .s_axis_b_tdata(f4_delay[F_DELAY-1]),

        .m_axis_result_tvalid(sum234_valid),
        .m_axis_result_tdata(sum234)
    );

    fp64_add add67 (
        .aclk(momentum_unit_if.clk),
        .aresetn(~momentum_unit_if.rst),

        .s_axis_a_tvalid(momentum_unit_if.in_valid && !momentum_unit_if.rst),
        .s_axis_a_tdata(momentum_unit_if.read_data[6]),

        .s_axis_b_tvalid(momentum_unit_if.in_valid && !momentum_unit_if.rst),
        .s_axis_b_tdata(momentum_unit_if.read_data[7]),

        .m_axis_result_tvalid(sum67_valid),
        .m_axis_result_tdata(sum67)
    );

    fp64_add add678 (
        .aclk(momentum_unit_if.clk),
        .aresetn(~momentum_unit_if.rst),

        .s_axis_a_tvalid(sum67_valid),
        .s_axis_a_tdata(sum67),

        .s_axis_b_tvalid(sum67_valid),
        .s_axis_b_tdata(f8_delay[F_DELAY-1]),

        .m_axis_result_tvalid(sum678_valid),
        .m_axis_result_tdata(sum678)
    );

    fp64_sub sub_mx (
        .aclk(momentum_unit_if.clk),
        .aresetn(~momentum_unit_if.rst),

        .s_axis_a_tvalid(sum234_valid),
        .s_axis_a_tdata(sum234),

        .s_axis_b_tvalid(sum678_valid),
        .s_axis_b_tdata(sum678),

        .m_axis_result_tvalid(momentum_x_valid),
        .m_axis_result_tdata(momentum_unit_if.momentum_x)
    );

    fp64_add add12 (
        .aclk(momentum_unit_if.clk),
        .aresetn(~momentum_unit_if.rst),

        .s_axis_a_tvalid(momentum_unit_if.in_valid && !momentum_unit_if.rst),
        .s_axis_a_tdata(momentum_unit_if.read_data[1]),

        .s_axis_b_tvalid(momentum_unit_if.in_valid && !momentum_unit_if.rst),
        .s_axis_b_tdata(momentum_unit_if.read_data[2]),

        .m_axis_result_tvalid(sum12_valid),
        .m_axis_result_tdata(sum12)
    );

    fp64_add add128 (
        .aclk(momentum_unit_if.clk),
        .aresetn(~momentum_unit_if.rst),

        .s_axis_a_tvalid(sum12_valid),
        .s_axis_a_tdata(sum12),

        .s_axis_b_tvalid(sum12_valid),
        .s_axis_b_tdata(f8_delay[F_DELAY-1]),

        .m_axis_result_tvalid(sum128_valid),
        .m_axis_result_tdata(sum128)
    );

    fp64_add add56 (
        .aclk(momentum_unit_if.clk),
        .aresetn(~momentum_unit_if.rst),

        .s_axis_a_tvalid(momentum_unit_if.in_valid && !momentum_unit_if.rst),
        .s_axis_a_tdata(momentum_unit_if.read_data[5]),

        .s_axis_b_tvalid(momentum_unit_if.in_valid && !momentum_unit_if.rst),
        .s_axis_b_tdata(momentum_unit_if.read_data[6]),

        .m_axis_result_tvalid(sum56_valid),
        .m_axis_result_tdata(sum56)
    );

    fp64_add add564 (
        .aclk(momentum_unit_if.clk),
        .aresetn(~momentum_unit_if.rst),

        .s_axis_a_tvalid(sum56_valid),
        .s_axis_a_tdata(sum56),

        .s_axis_b_tvalid(sum56_valid),
        .s_axis_b_tdata(f4_delay[F_DELAY-1]),

        .m_axis_result_tvalid(sum564_valid),
        .m_axis_result_tdata(sum564)
    );

    fp64_sub sub_my (
        .aclk(momentum_unit_if.clk),
        .aresetn(~momentum_unit_if.rst),

        .s_axis_a_tvalid(sum128_valid),
        .s_axis_a_tdata(sum128),

        .s_axis_b_tvalid(sum564_valid),
        .s_axis_b_tdata(sum564),

        .m_axis_result_tvalid(momentum_y_valid),
        .m_axis_result_tdata(momentum_unit_if.momentum_y)
    );

    assign momentum_unit_if.out_valid = momentum_x_valid && momentum_y_valid && !momentum_unit_if.rst;
    assign momentum_unit_if.out_address = address_delay[TOTAL_LATENCY-1];

    always_ff @(posedge momentum_unit_if.clk) begin
        f8_delay[0] <= momentum_unit_if.read_data[8];
        f4_delay[0] <= momentum_unit_if.read_data[4];

        for (int i = 1; i < F_DELAY; i++) begin
            f8_delay[i] <= f8_delay[i-1];
            f4_delay[i] <= f4_delay[i-1];
        end

        address_delay[0] <= momentum_unit_if.cell_address;

        for (int i = 1; i < TOTAL_LATENCY; i++)
            address_delay[i] <= address_delay[i-1];
    end

endmodule : momentum_unit