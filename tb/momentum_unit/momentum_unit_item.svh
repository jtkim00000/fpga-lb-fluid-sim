class momentum_unit_item #(
    parameter int NX = 3,
    parameter int NY = 3,
    parameter int ADDR_WIDTH = (NX * NY > 1) ? $clog2(NX * NY) : 1
) extends uvm_sequence_item;

    rand logic rst;
    rand logic in_valid;
    rand logic [ADDR_WIDTH-1:0] cell_address;
    rand logic [63:0] read_data [0:8];

    logic out_valid;
    logic [ADDR_WIDTH-1:0] out_address;
    logic [63:0] momentum_x;
    logic [63:0] momentum_y;

    constraint valid_address_c {
        cell_address < NX * NY;
    }

    constraint dist_reset_c {
        rst dist {
            1'b1 := 1,
            1'b0 := 99
        };
    }

    constraint dist_in_valid_c {
        in_valid dist {
            1'b1 := 99,
            1'b0 := 1
        };
    }

    // Bounded positive normal FP64 operands keep the software reference
    // applicable. Zero and special values can be tested explicitly later.
    constraint normal_population_c {
        foreach (read_data[i]) {
            read_data[i][63] == 1'b0;
            read_data[i][62:52] inside {[11'd1015:11'd1027]};
        }
    }

    `uvm_object_param_utils_begin(momentum_unit_item #(NX, NY, ADDR_WIDTH))
        `uvm_field_int(rst, UVM_ALL_ON)
        `uvm_field_int(in_valid, UVM_ALL_ON)
        `uvm_field_int(cell_address, UVM_ALL_ON)
        `uvm_field_sarray_int(read_data, UVM_ALL_ON)
        `uvm_field_int(out_valid, UVM_ALL_ON)
        `uvm_field_int(out_address, UVM_ALL_ON)
        `uvm_field_int(momentum_x, UVM_ALL_ON)
        `uvm_field_int(momentum_y, UVM_ALL_ON)
    `uvm_object_utils_end

    function new(string name = "momentum_unit_item");
        super.new(name);
    endfunction

endclass : momentum_unit_item
