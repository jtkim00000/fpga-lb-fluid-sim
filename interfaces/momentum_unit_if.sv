interface momentum_unit_if #(
    parameter int NX = 64,
    parameter int NY = 64,
    parameter int ADDR_WIDTH =
        (NX * NY > 1) ? $clog2(NX * NY) : 1
) (input bit clk);

    logic rst;
    logic in_valid;
    logic [ADDR_WIDTH-1:0] cell_address;
    logic [63:0] read_data [0:8];
    logic out_valid;
    logic [ADDR_WIDTH-1:0] out_address;
    logic [63:0] momentum_x;
    logic [63:0] momentum_y;

    clocking momentum_unit_cb @(posedge clk);
        default input #1step output #0;
        input out_valid, out_address, momentum_x, momentum_y;
        output rst, in_valid, cell_address, read_data;
    endclocking : momentum_unit_cb

    clocking momentum_unit_cbm @(posedge clk);
        default input #1step;
        input rst, in_valid, cell_address, read_data, out_valid, out_address, momentum_x, momentum_y;
    endclocking : momentum_unit_cbm

    modport DUT (
        input clk, rst, in_valid, cell_address, read_data,
        output out_valid, out_address, momentum_x, momentum_y
    );

    modport TEST (clocking momentum_unit_cb);

    modport MONITOR (clocking momentum_unit_cbm);

endinterface : momentum_unit_if