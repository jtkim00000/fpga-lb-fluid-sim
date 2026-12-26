class momentum_unit_sequence extends uvm_sequence #(momentum_unit_item);
    `uvm_object_utils(momentum_unit_sequence)

    function new(string name = "momentum_unit_sequence");
        super.new(name);
    endfunction : new

    virtual task body();
        repeat (500) begin
            req = momentum_unit_item::type_id::create("req");
            start_item(req);
            if (!req.randomize())
                `uvm_fatal("momentum_unit_RAND", "Could not randomize momentum_unit item")
            finish_item(req);
        end
    endtask : body

endclass : momentum_unit_sequence
