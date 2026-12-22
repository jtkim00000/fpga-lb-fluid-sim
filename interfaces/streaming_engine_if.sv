interface streaming_engine_if (input bit clk);

    clocking streaming_engine_cb @(posedge clk);
        default input #1step output #0;
    endclocking : streaming_engine_cb

    clocking streaming_engine_cbm @(posedge clk);
        default input #1step;
    endclocking : streaming_engine_cbm

    modport DUT (
        input clk
    );

    modport TEST (clocking streaming_engine_cb);

    modport MONITOR (clocking streaming_engine_cbm);

endinterface : streaming_engine_if