module momentum_unit #(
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
    output logic [63:0] momentum_x,
    output logic [63:0] momentum_y
);

    always_ff @(posedge clk) begin
        if (rst) begin
            out_valid <= 1'b0;
            out_address <= '0;
            momentum_x <= '0;
            momentum_y <= '0;
        end
        else begin
            out_valid <= in_valid;

            if (in_valid) begin
                // TODO: Replace the integer arithmetic below with FP64 Operator IP.
                momentum_x <=
                    read_data[2]
                    + read_data[3]
                    + read_data[4]
                    - read_data[6]
                    - read_data[7]
                    - read_data[8];

                momentum_y <=
                    read_data[1]
                    + read_data[2]
                    + read_data[8]
                    - read_data[4]
                    - read_data[5]
                    - read_data[6];

                out_address <= cell_address;
            end
        end
    end

endmodule : momentum_unit