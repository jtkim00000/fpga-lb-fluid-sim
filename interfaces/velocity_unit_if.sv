interface velocity_unit_if #(
    parameter int NX = 64,
    parameter int NY = 64,
    parameter int ADDR_WIDTH =
        (NX * NY > 1) ? $clog2(NX * NY) : 1
) (
    input bit clk
);

    logic rst;
    logic rho_valid;
    logic momentum_valid;
    logic [ADDR_WIDTH-1:0] cell_address;
    logic [63:0] rho;
    logic [63:0] momentum_x;
    logic [63:0] momentum_y;
    logic out_valid;
    logic [ADDR_WIDTH-1:0] out_address;
    logic [63:0] velocity_x;
    logic [63:0] velocity_y;

    clocking velocity_unit_cb @(posedge clk);
        default input #1step output #0;
        input out_valid, out_address, velocity_x, velocity_y;
        output rst, rho_valid, momentum_valid, cell_address, rho, momentum_x, momentum_y;
    endclocking : velocity_unit_cb

    clocking velocity_unit_cbm @(posedge clk);
        default input #1step;
        input out_valid, out_address, velocity_x, velocity_y, rst, rho_valid, momentum_valid, cell_address, rho, momentum_x, momentum_y;
    endclocking : velocity_unit_cbm

    modport DUT (
        input clk, rst, rho_valid, momentum_valid, cell_address, rho, momentum_x, momentum_y,
        output out_valid, out_address, velocity_x, velocity_y
    );

    modport TEST (clocking velocity_unit_cb);

    modport MONITOR (clocking velocity_unit_cbm);

endinterface : velocity_unit_if