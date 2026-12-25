class density_unit_coverage extends uvm_subscriber #(density_unit_item);
    `uvm_component_utils(density_unit_coverage)

    covergroup cg_density_unit_transaction with function sample(density_unit_item t);
        option.per_instance = 1;

        cp_write: coverpoint t.in_valid {
            bins non_write_cycle  = {0};
            bins write_cycle = {1};
        }
        cp_reset: coverpoint t.rst {
            bins non_reset_cycle  = {0};
            bins reset_cycle = {1};
        }

    endgroup : cg_density_unit_transaction

    density_unit_item trans;

    function new(string name, uvm_component parent);
        super.new(name, parent);
        cg_density_unit_transaction = new();
    endfunction : new

    virtual function void write(density_unit_item t);
        cg_density_unit_transaction.sample(t);
    endfunction : write
endclass : density_unit_coverage