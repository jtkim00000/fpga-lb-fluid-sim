class streaming_engine_coverage extends uvm_subscriber #(streaming_engine_item);
    `uvm_component_utils(streaming_engine_coverage)

    covergroup cg_streaming_engine_transaction with function sample(streaming_engine_item t);
        option.per_instance = 1;

        cp_write: coverpoint t.write_enable {
            bins non_write_cycle  = {0};
            bins write_cycle = {1};
        }
        cp_reset: coverpoint t.rst {
            bins non_reset_cycle  = {0};
            bins reset_cycle = {1};
        }

    endgroup : cg_streaming_engine_transaction

    streaming_engine_item trans;

    function new(string name, uvm_component parent);
        super.new(name, parent);
        cg_streaming_engine_transaction = new();
    endfunction : new

    virtual function void write(streaming_engine_item t);
        cg_streaming_engine_transaction.sample(t);
    endfunction : write
endclass : streaming_engine_coverage