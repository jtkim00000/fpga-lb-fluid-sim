module lbm_direction_banks (direction_bank_if direction_bank_if);

    localparam int NUM_CELLS = direction_bank_if.NX * direction_bank_if.NY;

    genvar i;
    generate
        for (i = 0; i < 9; i = i + 1) begin : direction_bank

            (* ram_style = "block" *)
            logic signed [direction_bank_if.DATA_WIDTH-1:0] memory [0:direction_bank_if.NUM_CELLS-1];

            always_ff @(posedge direction_bank_if.clk) begin
                if (direction_bank_if.write_enable && !direction_bank_if.rst)
                    memory[direction_bank_if.write_address] <= direction_bank_if.write_data[i];

                if (direction_bank_if.read_enable && !direction_bank_if.rst)
                    direction_bank_if.read_data[i] <= memory[direction_bank_if.read_address[i]];
            end
        end
    endgenerate

    always_ff @(posedge direction_bank_if.clk) begin
        if (direction_bank_if.rst)
            direction_bank_if.read_valid <= 1'b0;
        else
            direction_bank_if.read_valid <= direction_bank_if.read_enable;
    end

endmodule