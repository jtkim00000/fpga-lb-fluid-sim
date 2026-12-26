class velocity_unit_item #(
    parameter int NX = 3,
    parameter int NY = 3,
    parameter int ADDR_WIDTH = (NX * NY > 1) ? $clog2(NX * NY) : 1
) extends uvm_sequence_item;

    rand logic rst;
    rand logic rho_valid;
    rand logic momentum_valid;
    rand logic [ADDR_WIDTH-1:0] cell_address;
    rand logic [63:0] rho;
    rand logic [63:0] momentum_x;
    rand logic [63:0] momentum_y;

    logic out_valid;
    logic [ADDR_WIDTH-1:0] out_address;
    logic [63:0] velocity_x;
    logic [63:0] velocity_y;

    constraint valid_address_c {
        cell_address < NX * NY;
    }

    constraint dist_reset_c {
        rst dist {
            1'b1 := 1,
            1'b0 := 99
        };
    }

    constraint dist_rho_valid_c {
        rho_valid dist {
            1'b1 := 99,
            1'b0 := 1
        };
    }

    constraint dist_momentum_valid_c {
        momentum_valid dist {
            1'b1 := 99,
            1'b0 := 1
        };
    }
    
    constraint normal_operands_c {
        // Positive, finite, nonzero density.
        rho[63] == 1'b0;
        rho[62:52] inside {[11'd1015:11'd1027]};

        // Bounded normal momenta; either sign is allowed.
        momentum_x[62:52] inside {[11'd1015:11'd1027]};
        momentum_y[62:52] inside {[11'd1015:11'd1027]};
    }

    `uvm_object_param_utils_begin(velocity_unit_item #(NX, NY, ADDR_WIDTH))
        `uvm_field_int(rst, UVM_ALL_ON)
        `uvm_field_int(rho_valid, UVM_ALL_ON)
        `uvm_field_int(momentum_valid, UVM_ALL_ON)
        `uvm_field_int(cell_address, UVM_ALL_ON)
        `uvm_field_int(rho, UVM_ALL_ON)
        `uvm_field_int(momentum_x, UVM_ALL_ON)
        `uvm_field_int(momentum_y, UVM_ALL_ON)
        `uvm_field_int(out_valid, UVM_ALL_ON)
        `uvm_field_int(out_address, UVM_ALL_ON)
        `uvm_field_int(velocity_x, UVM_ALL_ON)
        `uvm_field_int(velocity_y, UVM_ALL_ON)
    `uvm_object_utils_end

    function new(string name = "velocity_unit_item");
        super.new(name);
    endfunction

endclass : velocity_unit_item
