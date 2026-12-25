module density_unit #(
    parameter int NX = 64,
    parameter int NY = 64,
    parameter int ADDR_WIDTH =
        (NX * NY > 1) ? $clog2(NX * NY) : 1
)(
    input logic clk,
    input logic rst,

    input logic in_valid,
    input logic [ADDR_WIDTH-1:0] cell_address,
    input logic [63:0] read_data [0:8],

    output logic out_valid,
    output logic [ADDR_WIDTH-1:0] out_address,
    output logic [63:0] rho
);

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
        .aclk(clk),
        .aresetn(~rst),

        .s_axis_a_tvalid(in_valid && !rst),
        .s_axis_a_tdata(read_data[0]),

        .s_axis_b_tvalid(in_valid && !rst),
        .s_axis_b_tdata(read_data[1]),

        .m_axis_result_tvalid(sum01_valid),
        .m_axis_result_tdata(sum01)
    );

    fp64_add add23 (
        .aclk(clk),
        .aresetn(~rst),

        .s_axis_a_tvalid(in_valid && !rst),
        .s_axis_a_tdata(read_data[2]),

        .s_axis_b_tvalid(in_valid && !rst),
        .s_axis_b_tdata(read_data[3]),

        .m_axis_result_tvalid(sum23_valid),
        .m_axis_result_tdata(sum23)
    );

    fp64_add add45 (
        .aclk(clk),
        .aresetn(~rst),

        .s_axis_a_tvalid(in_valid && !rst),
        .s_axis_a_tdata(read_data[4]),

        .s_axis_b_tvalid(in_valid && !rst),
        .s_axis_b_tdata(read_data[5]),

        .m_axis_result_tvalid(sum45_valid),
        .m_axis_result_tdata(sum45)
    );

    fp64_add add67 (
        .aclk(clk),
        .aresetn(~rst),

        .s_axis_a_tvalid(in_valid && !rst),
        .s_axis_a_tdata(read_data[6]),

        .s_axis_b_tvalid(in_valid && !rst),
        .s_axis_b_tdata(read_data[7]),

        .m_axis_result_tvalid(sum67_valid),
        .m_axis_result_tdata(sum67)
    );

    fp64_add add0123 (
        .aclk(clk),
        .aresetn(~rst),

        .s_axis_a_tvalid(sum01_valid),
        .s_axis_a_tdata(sum01),

        .s_axis_b_tvalid(sum23_valid),
        .s_axis_b_tdata(sum23),

        .m_axis_result_tvalid(sum0123_valid),
        .m_axis_result_tdata(sum0123)
    );

    fp64_add add4567 (
        .aclk(clk),
        .aresetn(~rst),

        .s_axis_a_tvalid(sum45_valid),
        .s_axis_a_tdata(sum45),

        .s_axis_b_tvalid(sum67_valid),
        .s_axis_b_tdata(sum67),

        .m_axis_result_tvalid(sum4567_valid),
        .m_axis_result_tdata(sum4567)
    );

    fp64_add add01234567 (
        .aclk(clk),
        .aresetn(~rst),

        .s_axis_a_tvalid(sum0123_valid),
        .s_axis_a_tdata(sum0123),

        .s_axis_b_tvalid(sum4567_valid),
        .s_axis_b_tdata(sum4567),

        .m_axis_result_tvalid(sum01234567_valid),
        .m_axis_result_tdata(sum01234567)
    );

    fp64_add addrho (
        .aclk(clk),
        .aresetn(~rst),

        .s_axis_a_tvalid(sum01234567_valid),
        .s_axis_a_tdata(sum01234567),

        .s_axis_b_tvalid(sum01234567_valid),
        .s_axis_b_tdata(f8_delay[F8_DELAY-1]),

        .m_axis_result_tvalid(rho_valid),
        .m_axis_result_tdata(rho)
    );

    assign out_valid = rho_valid && !rst;
    assign out_address = address_delay[TOTAL_LATENCY-1];


    always_ff @(posedge clk) begin
        f8_delay[0] <= read_data[8];

        for (int i = 1; i < F8_DELAY; i++)
            f8_delay[i] <= f8_delay[i-1];

        address_delay[0] <= cell_address;

        for (int i = 1; i < TOTAL_LATENCY; i++)
            address_delay[i] <= address_delay[i-1];
    end

endmodule : density_unit