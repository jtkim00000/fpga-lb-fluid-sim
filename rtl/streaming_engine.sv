module streaming_engine #(
    parameter int NX = 64,
    parameter int NY = 64,
    parameter int DATA_WIDTH = 64,
    parameter int ADDR_WIDTH = (NX * NY > 1) ? $clog2(NX * NY) : 1
) (streaming_engine_if streaming_engine_if);

    logic [ADDR_WIDTH-1:0] delayed_dest_address;

    always_ff @(posedge clk) begin
        if (rst)
            delayed_dest_address <= '0;
        else if (read_enable)
            delayed_dest_address <= dest_address;
    end

    always_comb begin
        // Read Portion
        read_enable = request_valid && !rst;
        read_address[0] = dest_address;

        if (dest_address < NX)
            read_address[1] = dest_address + NX * (NY - 1);
        else
            read_address[1] = dest_address - NX;

        if(dest_address < NX && (dest_address % NX) == 0)
            read_address[2] = dest_address + NX * (NY - 1)  + (NX - 1);
        else if(dest_address < NX)
            read_address[2] =  dest_address + NX * (NY - 1) - 1;
        else if((dest_address % NX) == 0)
            read_address[2] = dest_address - NX + (NX - 1);
        else
            read_address[2] = dest_address - NX - 1;

        if ((dest_address % NX) == 0)
            read_address[3] = dest_address + (NX - 1);
        else
            read_address[3] = dest_address - 1;

        if(dest_address >= NX * (NY - 1) && (dest_address % NX) == 0)
            read_address[4] = dest_address - NX * (NY - 1) + (NX - 1);
        else if(dest_address >= NX * (NY - 1))
            read_address[4] = dest_address - NX * (NY - 1) - 1;
        else if((dest_address % NX) == 0)
            read_address[4] = dest_address + NX + (NX - 1);
        else
            read_address[4] = dest_address + NX - 1;

        if (dest_address >= NX * (NY - 1))
            read_address[5] = dest_address - NX * (NY - 1);
        else
            read_address[5] = dest_address + NX;

        if(dest_address >= NX * (NY - 1) && (dest_address % NX) == (NX - 1))
            read_address[6] = dest_address - NX * (NY - 1) - (NX - 1);
        else if(dest_address >= NX * (NY - 1))
            read_address[6] = dest_address - NX * (NY - 1) + 1;
        else if((dest_address % NX) == (NX - 1))
            read_address[6] = dest_address + NX - (NX - 1);
        else
            read_address[6] = dest_address + NX + 1;

        if ((dest_address % NX) == (NX - 1))
            read_address[7] = dest_address - (NX - 1);
        else
            read_address[7] = dest_address + 1;

        if(dest_address < NX && (dest_address % NX) == (NX - 1))
            read_address[8] = dest_address + NX * (NY - 1) - (NX - 1);
        else if(dest_address < NX)
            read_address[8] =  dest_address + NX * (NY - 1) + 1;
        else if((dest_address % NX) == (NX - 1))
            read_address[8] = dest_address - NX - (NX - 1);
        else
            read_address[8] = dest_address - NX + 1;


        // Write Portion
        write_data = read_data;
        write_address = delayed_dest_address;
        write_enable = read_valid && !rst;
    end

endmodule : streaming_engine