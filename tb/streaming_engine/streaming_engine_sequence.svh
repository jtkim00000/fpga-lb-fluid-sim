class streaming_engine_sequence extends uvm_sequence #(streaming_engine_item);
    `uvm_object_utils(streaming_engine_sequence)

    function new(string name = "streaming_engine_sequence");
        super.new(name);
    endfunction : new

    virtual task body();
        repeat (50) begin
            req = streaming_engine_item::type_id::create("req");
            start_item(req);
            if (!req.randomize())
                `uvm_fatal("streaming_engine_RAND", "Could not randomize streaming_engine item")
            finish_item(req);
        end
    endtask : body

endclass : streaming_engine_sequence
