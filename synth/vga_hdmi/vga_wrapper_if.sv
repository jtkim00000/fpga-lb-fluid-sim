interface vga_wrapper_if (input bit clk);

    logic clk_25MHz;
    logic clk_125MHz;
	logic reset;
	logic hdmi_clk_n;
	logic hdmi_clk_p;
	logic [2:0] hdmi_tx_n;
	logic [2:0] hdmi_tx_p;

    modport DUT (
        input clk_25MHz, clk_125MHz, reset,
        output hdmi_clk_n, hdmi_clk_p, hdmi_tx_n, hdmi_tx_p
    );

endinterface : vga_wrapper_if