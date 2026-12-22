class direction_bank_coverage extends uvm_subscriber #(direction_bank_item);
    `uvm_component_utils(direction_bank_coverage)

    covergroup cg_direction_bank_transaction with function sample(direction_bank_item t);
        option.per_instance = 1;

        cp_write: coverpoint t.write_enable {
            bins non_write_cycle  = {0};
            bins write_cycle = {1};
        }

        cp_read: coverpoint t.read_enable {
            bins non_read_cycle  = {0};
            bins read_cycle = {1};
        }

        cp_reset: coverpoint t.rst {
            bins non_reset_cycle  = {0};
            bins reset_cycle = {1};
        }

    endgroup : cg_direction_bank_transaction

    direction_bank_item trans;

    function new(string name, uvm_component parent);
        super.new(name, parent);
        cg_direction_bank_transaction = new();
    endfunction : new

    virtual function void write(direction_bank_item t);
        cg_direction_bank_transaction.sample(t);
    endfunction : write
endclass : direction_bank_coverage