`timescale 1ns / 1ps

module vga_wrapper(vga_wrapper_if vga_if);

	logic hsync, vsync, video_active;
	logic [7:0] red, green, blue;
	logic [9:0] x_pix, y_pix;

    assign red = video_active ? x_pix[7:0] : 8'h00;
    assign blue = video_active ? (y_pix[7:0] - x_pix[7:0]) : 8'h00;
    assign green = video_active ? (y_pix[7:0] + x_pix[7:0]) : 8'h00;

	// assign red = video_active ? 8'hFF : 8'h00;
    // assign blue = video_active ? 8'hFF : 8'h00;
    // assign green = video_active ? 8'hFF : 8'h00;

	vga_sync vga (
		.clk(vga_if.clk_25MHz),
		.reset(vga_if.reset),
		.hsync(hsync),
		.vsync(vsync),
		.video_active(video_active),
		.px(x_pix),
		.py(y_pix)
	);

	hdmi_tx_0 vga_to_hdmi (
		.pix_clk(vga_if.clk_25MHz),
		.pix_clkx5(vga_if.clk_125MHz),
		.pix_clk_locked(~vga_if.reset),
		.rst(vga_if.reset),
		.red(red),
		.green(green),
		.blue(blue),
		.hsync(hsync),
		.vsync(vsync),
		.vde(video_active),
		.TMDS_CLK_P(vga_if.hdmi_clk_p),          
		.TMDS_CLK_N(vga_if.hdmi_clk_n),          
		.TMDS_DATA_P(vga_if.hdmi_tx_p),         
		.TMDS_DATA_N(vga_if.hdmi_tx_n)          
	);

endmodule : vga_wrapper