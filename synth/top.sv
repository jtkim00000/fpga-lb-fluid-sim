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

    // The board XDC defines the only primary clock, on the clk input.
    // clk_wiz_0 uses No_buffer because these buffers are external to it.
    IBUF clock_input_buffer (.I(clk), .O(clk_input));
    BUFG reference_clock_buffer (.I(clk_input), .O(clk_100MHz));

    clk_wiz_0 clk_wiz (
        .clk_out1(clk_25MHz),
        .clk_out2(clk_125MHz),
        .reset(1'b0),
        .locked(clock_locked),
        .clk_in1(clk_100MHz)
    );

    // Synchronize the asynchronous button and MMCM status on the reference
    // clock, which keeps running even if the MMCM loses lock.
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

    // Assert from the registered request; release on the pixel clock after
    // two edges. The initialization holds video in reset during startup.
    (* ASYNC_REG = "TRUE", SHREG_EXTRACT = "NO" *)
    logic [1:0] video_reset_pipe = 2'b11;

    always_ff @(posedge clk_25MHz or posedge reset_request) begin
        if (reset_request)
            video_reset_pipe <= 2'b11;
        else
            video_reset_pipe <= {video_reset_pipe[0], 1'b0};
    end

    vga_wrapper vga (
        .clk_25MHz(clk_25MHz),
        .clk_125MHz(clk_125MHz),
        .reset(video_reset_pipe[1]),
        .hdmi_clk_n(hdmi_clk_n),
        .hdmi_clk_p(hdmi_clk_p),
        .hdmi_tx_n(hdmi_tx_n),
        .hdmi_tx_p(hdmi_tx_p)
    );

endmodule : top
