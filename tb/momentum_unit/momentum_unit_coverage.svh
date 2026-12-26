class momentum_unit_coverage extends uvm_subscriber #(momentum_unit_item);
    `uvm_component_utils(momentum_unit_coverage)

    covergroup cg_momentum_unit_transaction with function sample(momentum_unit_item t);
        option.per_instance = 1;

        cp_write: coverpoint t.in_valid {
            bins non_write_cycle  = {0};
            bins write_cycle = {1};
        }
        cp_reset: coverpoint t.rst {
            bins non_reset_cycle  = {0};
            bins reset_cycle = {1};
        }

    endgroup : cg_momentum_unit_transaction

    momentum_unit_item trans;

    function new(string name, uvm_component parent);
        super.new(name, parent);
        cg_momentum_unit_transaction = new();
    endfunction : new

    virtual function void write(momentum_unit_item t);
        cg_momentum_unit_transaction.sample(t);
    endfunction : write
endclass : momentum_unit_coverage