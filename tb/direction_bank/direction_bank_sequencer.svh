class direction_bank_sequencer extends uvm_sequencer #(direction_bank_item);
    `uvm_component_utils(direction_bank_sequencer)

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction : new

endclass : direction_bank_sequencer