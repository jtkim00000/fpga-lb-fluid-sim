module streaming_engine (streaming_engine_if.DUT streaming_engine_if);

    localparam int NX = streaming_engine_if.NX;
    localparam int NY = streaming_engine_if.NY;
    localparam int ADDR_WIDTH = streaming_engine_if.ADDR_WIDTH;

    logic [ADDR_WIDTH-1:0] delayed_dest_address;

    always_ff @(posedge streaming_engine_if.clk) begin
        if (streaming_engine_if.rst)
            delayed_dest_address <= '0;
        else if (streaming_engine_if.read_enable)
            delayed_dest_address <= streaming_engine_if.dest_address;
    end

    always_comb begin
        // Read Portion
        streaming_engine_if.read_enable = streaming_engine_if.request_valid && !streaming_engine_if.rst;
        streaming_engine_if.read_address[0] = streaming_engine_if.dest_address;

        if (streaming_engine_if.dest_address < NX)
            streaming_engine_if.read_address[1] = streaming_engine_if.dest_address + NX * (NY - 1);
        else
            streaming_engine_if.read_address[1] = streaming_engine_if.dest_address - NX;

        if(streaming_engine_if.dest_address < NX && (streaming_engine_if.dest_address % NX) == 0)
            streaming_engine_if.read_address[2] = streaming_engine_if.dest_address + NX * (NY - 1)  + (NX - 1);
        else if(streaming_engine_if.dest_address < NX)
            streaming_engine_if.read_address[2] =  streaming_engine_if.dest_address + NX * (NY - 1) - 1;
        else if((streaming_engine_if.dest_address % NX) == 0)
            streaming_engine_if.read_address[2] = streaming_engine_if.dest_address - NX + (NX - 1);
        else
            streaming_engine_if.read_address[2] = streaming_engine_if.dest_address - NX - 1;

        if ((streaming_engine_if.dest_address % NX) == 0)
            streaming_engine_if.read_address[3] = streaming_engine_if.dest_address + (NX - 1);
        else
            streaming_engine_if.read_address[3] = streaming_engine_if.dest_address - 1;

        if(streaming_engine_if.dest_address >= NX * (NY - 1) && (streaming_engine_if.dest_address % NX) == 0)
            streaming_engine_if.read_address[4] = streaming_engine_if.dest_address - NX * (NY - 1) + (NX - 1);
        else if(streaming_engine_if.dest_address >= NX * (NY - 1))
            streaming_engine_if.read_address[4] = streaming_engine_if.dest_address - NX * (NY - 1) - 1;
        else if((streaming_engine_if.dest_address % NX) == 0)
            streaming_engine_if.read_address[4] = streaming_engine_if.dest_address + NX + (NX - 1);
        else
            streaming_engine_if.read_address[4] = streaming_engine_if.dest_address + NX - 1;

        if (streaming_engine_if.dest_address >= NX * (NY - 1))
            streaming_engine_if.read_address[5] = streaming_engine_if.dest_address - NX * (NY - 1);
        else
            streaming_engine_if.read_address[5] = streaming_engine_if.dest_address + NX;

        if(streaming_engine_if.dest_address >= NX * (NY - 1) && (streaming_engine_if.dest_address % NX) == (NX - 1))
            streaming_engine_if.read_address[6] = streaming_engine_if.dest_address - NX * (NY - 1) - (NX - 1);
        else if(streaming_engine_if.dest_address >= NX * (NY - 1))
            streaming_engine_if.read_address[6] = streaming_engine_if.dest_address - NX * (NY - 1) + 1;
        else if((streaming_engine_if.dest_address % NX) == (NX - 1))
            streaming_engine_if.read_address[6] = streaming_engine_if.dest_address + NX - (NX - 1);
        else
            streaming_engine_if.read_address[6] = streaming_engine_if.dest_address + NX + 1;

        if ((streaming_engine_if.dest_address % NX) == (NX - 1))
            streaming_engine_if.read_address[7] = streaming_engine_if.dest_address - (NX - 1);
        else
            streaming_engine_if.read_address[7] = streaming_engine_if.dest_address + 1;

        if(streaming_engine_if.dest_address < NX && (streaming_engine_if.dest_address % NX) == (NX - 1))
            streaming_engine_if.read_address[8] = streaming_engine_if.dest_address + NX * (NY - 1) - (NX - 1);
        else if(streaming_engine_if.dest_address < NX)
            streaming_engine_if.read_address[8] =  streaming_engine_if.dest_address + NX * (NY - 1) + 1;
        else if((streaming_engine_if.dest_address % NX) == (NX - 1))
            streaming_engine_if.read_address[8] = streaming_engine_if.dest_address - NX - (NX - 1);
        else
            streaming_engine_if.read_address[8] = streaming_engine_if.dest_address - NX + 1;


        // Write Portion
        streaming_engine_if.write_data = streaming_engine_if.read_data;
        streaming_engine_if.write_address = delayed_dest_address;
        streaming_engine_if.write_enable = streaming_engine_if.read_valid && !streaming_engine_if.rst;
    end

endmodule : streaming_engine