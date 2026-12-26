class velocity_unit_sequencer extends uvm_sequencer #(velocity_unit_item);
    `uvm_component_utils(velocity_unit_sequencer)

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction : new

endclass : velocity_unit_sequencer