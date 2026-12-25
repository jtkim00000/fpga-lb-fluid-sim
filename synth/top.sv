module top (
    input clk,
    input reset_btn,
    // HDMI/VGA Output Display
    output hdmi_clk_n,
    output hdmi_clk_p,
    output [2:0] hdmi_tx_n,
    output [2:0] hdmi_tx_p
);

    logic clk_input;
    logic clk_100MHz;
    logic clock_locked;
    logic clk_25MHz;
    logic clk_125MHz;

    IBUF clock_input_buffer (.I(clk), .O(clk_input));
    BUFG reference_clock_buffer (.I(clk_input), .O(clk_100MHz));

    clk_wiz_0 clk_wiz (
        .clk_out1(clk_25MHz),
        .clk_out2(clk_125MHz),
        .reset(1'b0),
        .locked(clock_locked),
        .clk_in1(clk_100MHz)
    );

    // VGA Output
    (* ASYNC_REG = "TRUE", SHREG_EXTRACT = "NO" *)
    logic [1:0] reset_button_sync = 2'b00;
    (* ASYNC_REG = "TRUE", SHREG_EXTRACT = "NO" *)
    logic [1:0] clock_locked_sync = 2'b00;
    logic reset_request = 1'b1;

    always_ff @(posedge clk_100MHz) begin
        reset_button_sync <= {reset_button_sync[0], reset_btn};
        clock_locked_sync <= {clock_locked_sync[0], clock_locked};
        // Register the combination: a flip-flop output drives async reset.
        reset_request <= reset_button_sync[1] || !clock_locked_sync[1];
    end

    (* ASYNC_REG = "TRUE", SHREG_EXTRACT = "NO" *)
    logic [1:0] video_reset_pipe = 2'b11;

    always_ff @(posedge clk_25MHz or posedge reset_request) begin
        if (reset_request)
            video_reset_pipe <= 2'b11;
        else
            video_reset_pipe <= {video_reset_pipe[0], 1'b0};
    end

    vga_wrapper_if vga_if (.clk(clk));

    vga_wrapper vga (vga_if.DUT);

    assign vga_if.clk_25MHz = clk_25MHz;
    assign vga_if.clk_125MHz = clk_125MHz;
    assign vga_if.reset = video_reset_pipe[1];

    assign hdmi_clk_n = vga_if.hdmi_clk_n;
    assign hdmi_clk_p = vga_if.hdmi_clk_p;
    assign hdmi_tx_n = vga_if.hdmi_tx_n;
    assign hdmi_tx_p = vga_if.hdmi_tx_p;

endmodule : top
