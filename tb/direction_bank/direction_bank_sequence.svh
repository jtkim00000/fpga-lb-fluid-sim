class direction_bank_sequence extends uvm_sequence #(direction_bank_item);
    `uvm_object_utils(direction_bank_sequence)

    function new(string name = "direction_bank_sequence");
        super.new(name);
    endfunction : new

    virtual task body();
        // Reset controls first. Reset does not initialize the RAM contents.
        repeat (2) begin
            req = direction_bank_item::type_id::create("reset_req");
            start_item(req);
            req.rst = 1;
            finish_item(req);
        end

        // Initialize every address used by the constrained random traffic.
        for (int addr = 0; addr < direction_bank_item#()::TEST_ADDRS; addr++) begin
            req = direction_bank_item::type_id::create("init_req");
            start_item(req);
            req.write_enable = 1;
            req.write_address = addr;
            foreach (req.write_data[i]) req.write_data[i] = -(addr * 9 + i + 1);
            finish_item(req);
        end

        // Read nine independently addressed banks, including address boundaries.
        for (int addr = 0; addr < direction_bank_item#()::TEST_ADDRS; addr++) begin
            req = direction_bank_item::type_id::create("read_req");
            start_item(req);
            req.read_enable = 1;
            foreach (req.read_address[i])
                req.read_address[i] = (addr + i) % direction_bank_item#()::TEST_ADDRS;
            finish_item(req);
        end

        // Same-address read/write must return the old value in this RTL.
        req = direction_bank_item::type_id::create("read_write_req");
        start_item(req);
        req.read_enable = 1;
        req.write_enable = 1;
        foreach (req.write_data[i]) req.write_data[i] = 1000 + i;
        finish_item(req);

        // Reset must suppress these writes and retain the previous RAM contents.
        req = direction_bank_item::type_id::create("reset_write_req");
        start_item(req);
        req.rst = 1;
        req.read_enable = 1;
        req.write_enable = 1;
        foreach (req.write_data[i]) req.write_data[i] = 2000 + i;
        finish_item(req);

        req = direction_bank_item::type_id::create("retained_data_req");
        start_item(req);
        req.read_enable = 1;
        finish_item(req);

        repeat (50) begin
            req = direction_bank_item::type_id::create("req");
            start_item(req);
            if (!req.randomize())
                `uvm_fatal("direction_bank_RAND", "Could not randomize direction_bank item")
            finish_item(req);
        end

        req = direction_bank_item::type_id::create("idle_req");
        start_item(req);
        finish_item(req);
    endtask : body

endclass : direction_bank_sequence
