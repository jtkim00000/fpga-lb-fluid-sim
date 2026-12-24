class streaming_engine_item #(
    parameter int NX = 3,
    parameter int NY = 3,
    parameter int DATA_WIDTH = 64,
    parameter int ADDR_WIDTH = (NX * NY > 1) ? $clog2(NX * NY) : 1
) extends uvm_sequence_item;

    rand logic rst;
    rand logic [ADDR_WIDTH-1:0] dest_address;
    rand logic read_valid;
    rand logic [DATA_WIDTH-1:0] read_data [0:8];
    rand logic request_valid;
    logic [ADDR_WIDTH-1:0] read_address [0:8];
    logic read_enable;
    logic [ADDR_WIDTH-1:0] write_address;
    logic [DATA_WIDTH-1:0] write_data [0:8];
    logic write_enable;

    constraint valid_address_c {
        dest_address < NX * NY;
    }

    constraint dist_reset_c {
        rst dist {
            1'b1 := 5,
            1'b0 := 95
        };
    }

    `uvm_object_param_utils_begin(streaming_engine_item #(NX, NY, DATA_WIDTH, ADDR_WIDTH))
        `uvm_field_int(rst, UVM_ALL_ON)
        `uvm_field_int(dest_address, UVM_ALL_ON)
        `uvm_field_int(read_valid, UVM_ALL_ON)
        `uvm_field_sarray_int(read_data, UVM_ALL_ON)
        `uvm_field_int(request_valid, UVM_ALL_ON)
        `uvm_field_sarray_int(read_address, UVM_ALL_ON)
        `uvm_field_int(read_enable, UVM_ALL_ON)
        `uvm_field_int(write_address, UVM_ALL_ON)
        `uvm_field_sarray_int(write_data, UVM_ALL_ON)
        `uvm_field_int(write_enable, UVM_ALL_ON)
    `uvm_object_utils_end

    function new(string name = "streaming_engine_item");
        super.new(name);
    endfunction

endclass : streaming_engine_item
