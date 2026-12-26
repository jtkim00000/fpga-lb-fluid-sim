class velocity_unit_coverage extends uvm_subscriber #(velocity_unit_item);
    `uvm_component_utils(velocity_unit_coverage)

    covergroup cg_velocity_unit_transaction with function sample(velocity_unit_item t);
        option.per_instance = 1;

        cp_momentum_write: coverpoint t.momentum_valid {
            bins non_write_cycle  = {0};
            bins write_cycle = {1};
        }
        cp_rho_valid: coverpoint t.rho_valid {
            bins non_write_cycle  = {0};
            bins write_cycle = {1};
        }
        cp_reset: coverpoint t.rst {
            bins non_reset_cycle  = {0};
            bins reset_cycle = {1};
        }

    endgroup : cg_velocity_unit_transaction

    velocity_unit_item trans;

    function new(string name, uvm_component parent);
        super.new(name, parent);
        cg_velocity_unit_transaction = new();
    endfunction : new

    virtual function void write(velocity_unit_item t);
        cg_velocity_unit_transaction.sample(t);
    endfunction : write
endclass : velocity_unit_coverage