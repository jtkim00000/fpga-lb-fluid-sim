class direction_bank_sequence extends uvm_sequence #(direction_bank_item);
    `uvm_object_utils(direction_bank_sequence)

    function new(string name = "direction_bank_sequence");
        super.new(name);
    endfunction : new

    virtual task body();
        repeat (50) begin
            req = direction_bank_item::type_id::create("req");
            start_item(req);
            if (!req.randomize())
                `uvm_fatal("direction_bank_RAND", "Could not randomize direction_bank item")
            finish_item(req);
        end
    endtask : body

endclass : direction_bank_sequence