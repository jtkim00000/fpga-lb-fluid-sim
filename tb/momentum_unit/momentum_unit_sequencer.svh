class momentum_unit_sequencer extends uvm_sequencer #(momentum_unit_item);
    `uvm_component_utils(momentum_unit_sequencer)

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction : new

endclass : momentum_unit_sequencer