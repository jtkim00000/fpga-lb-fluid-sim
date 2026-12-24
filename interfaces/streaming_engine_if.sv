interface streaming_engine_if #(
    parameter int NX = 64,
    parameter int NY = 64,
    parameter int DATA_WIDTH = 64,
    parameter int ADDR_WIDTH = (NX * NY > 1) ? $clog2(NX * NY) : 1
) (input bit clk);

    logic rst;
    logic [ADDR_WIDTH-1:0] dest_address;
    logic read_valid;
    logic [DATA_WIDTH-1:0] read_data [0:8];
    logic request_valid;
    logic [ADDR_WIDTH-1:0] read_address [0:8];
    logic read_enable;
    logic [ADDR_WIDTH-1:0] write_address;
    logic [DATA_WIDTH-1:0] write_data [0:8];
    logic write_enable;

    clocking streaming_engine_cb @(posedge clk);
        default input #1step output #0;
        input read_address, read_enable, write_address, write_data, write_enable;
        output rst, dest_address, read_valid, read_data, request_valid;
    endclocking : streaming_engine_cb

    clocking streaming_engine_cbm @(posedge clk);
        default input #1step;
        input rst, dest_address, read_valid, read_data, request_valid, read_address, read_enable, write_address, write_data, write_enable;
    endclocking : streaming_engine_cbm

    modport DUT (
        input clk, rst, dest_address, read_valid, read_data, request_valid,
        output read_address, read_enable, write_address, write_data, write_enable
    );

    modport TEST (clocking streaming_engine_cb);

    modport MONITOR (clocking streaming_engine_cbm);

endinterface : streaming_engine_if
