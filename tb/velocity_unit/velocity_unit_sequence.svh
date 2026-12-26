class velocity_unit_sequence extends uvm_sequence #(velocity_unit_item);
    `uvm_object_utils(velocity_unit_sequence)

    function new(string name = "velocity_unit_sequence");
        super.new(name);
    endfunction : new

    virtual task body();
        repeat (500) begin
            req = velocity_unit_item::type_id::create("req");
            start_item(req);
            if (!req.randomize())
                `uvm_fatal("velocity_unit_RAND", "Could not randomize velocity_unit item")
            finish_item(req);
        end
    endtask : body

endclass : velocity_unit_sequence
