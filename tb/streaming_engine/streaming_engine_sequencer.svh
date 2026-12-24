class streaming_engine_sequencer extends uvm_sequencer #(streaming_engine_item);
    `uvm_component_utils(streaming_engine_sequencer)

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction : new

endclass : streaming_engine_sequencer