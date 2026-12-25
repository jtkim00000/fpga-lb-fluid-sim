class density_unit_sequencer extends uvm_sequencer #(density_unit_item);
    `uvm_component_utils(density_unit_sequencer)

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction : new

endclass : density_unit_sequencer