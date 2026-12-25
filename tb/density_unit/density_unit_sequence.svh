class density_unit_sequence extends uvm_sequence #(density_unit_item);
    `uvm_object_utils(density_unit_sequence)

    function new(string name = "density_unit_sequence");
        super.new(name);
    endfunction : new

    virtual task body();
        repeat (500) begin
            req = density_unit_item::type_id::create("req");
            start_item(req);
            if (!req.randomize())
                `uvm_fatal("density_unit_RAND", "Could not randomize density_unit item")
            finish_item(req);
        end
    endtask : body

endclass : density_unit_sequence
