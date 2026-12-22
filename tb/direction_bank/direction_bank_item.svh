class direction_bank_item #(
    parameter int NX = 64,
    parameter int NY = 64,
    parameter int DATA_WIDTH = 64,
    parameter int ADDR_WIDTH = (NX * NY > 1) ? $clog2(NX * NY) : 1
) extends uvm_sequence_item;

    logic rst;
    logic read_enable;
    logic [ADDR_WIDTH-1:0] read_address [0:8];
    logic signed [DATA_WIDTH-1:0] read_data [0:8];
    logic read_valid;
    logic write_enable;
    logic [ADDR_WIDTH-1:0] write_address;
    logic signed [DATA_WIDTH-1:0] write_data [0:8];

    constraint write_data_c {
        read_address < 10;    // Limit to 16 addresses for simulation
        write_address < 10;    // Limit to 16 addresses for simulation
    }

    constraint dist_reset_c {
        reset dist {
            1'b1 := 5,
            1'b0 := 95
        };
    }

    constraint dist_write_en_c {
        write_enable dist {
            1'b0 := 5,
            1'b1 := 95
        };
    }
    
    constraint dist_read_en_c {
        read_enable dist {
            1'b0 := 5,
            1'b1 := 95
        };
    }

    `uvm_object_utils_begin(direction_bank_item)
        direction_bank_item #(NX, NY, DATA_WIDTH, ADDR_WIDTH)
        `uvm_field_int(rst, UVM_ALL_ON)
        `uvm_field_int(read_enable, UVM_ALL_ON)
        `uvm_field_int(read_address, UVM_ALL_ON)
        `uvm_field_int(read_data, UVM_ALL_ON)
        `uvm_field_int(read_valid, UVM_ALL_ON)
        `uvm_field_int(write_enable, UVM_ALL_ON)
        `uvm_field_int(write_address, UVM_ALL_ON)
        `uvm_field_int(write_data, UVM_ALL_ON)
    `uvm_object_utils_end

    function new(string name = "direction_bank_item");
        super.new(name);
    endfunction

endclass : direction_bank_item