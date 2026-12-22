interface direction_bank_if #(
    parameter int NX = 64,
    parameter int NY = 64,
    parameter int DATA_WIDTH = 64,
    parameter int ADDR_WIDTH = (NX * NY > 1) ? $clog2(NX * NY) : 1
) (input bit clk);

    logic rst;
    logic read_enable;
    logic [ADDR_WIDTH-1:0] read_address [0:8];
    logic signed [DATA_WIDTH-1:0] read_data [0:8];
    logic read_valid;
    logic write_enable;
    logic [ADDR_WIDTH-1:0] write_address;
    logic signed [DATA_WIDTH-1:0] write_data [0:8];

    clocking direction_bank_cb @(posedge clk)
        default input #1step output #0;
        input read_valid, read_data;
        output clk, rst, read_enable, read_address, write_enable, write_address, write_data,
    endclocking : direction_bank_cb

    clocking direction_bank_cbm @(posedge clk)
        default input #1step;
        input clk, rst, read_enable, read_address, write_enable, write_address, write_data, read_valid, read_data;
    endclocking : direction_bank_cbm

    modport DUT (
        input clk, rst, read_enable, read_address, write_enable, write_address, write_data,
        output read_valid, read_data
    );

    modport TEST (clocking direction_bank_cb);

    modport MONITOR (clocking direction_bank_cbm);

endinterface : direction_bank_if