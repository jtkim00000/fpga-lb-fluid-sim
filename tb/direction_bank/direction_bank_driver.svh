class direction_bank_driver extends uvm_driver #(direction_bank_item);
    `uvm_component_utils(direction_bank_driver)

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction : new

    virtual direction_bank_if.TEST vif;

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if(!uvm_config_db #(virtual direction_bank_if.TEST)::get(this, "", "vif", vif)) begin
            `uvm_fatal(get_type_name(), "Didn't get handle to virtual interface direction_bank_if")
        end
    endfunction : build_phase

    virtual task run_phase(uvm_phase phase);
        direction_bank_item tr;

        forever begin
            seq_item_port.get_next_item(tr);

            @(vif.direction_bank_cb);
            vif.direction_bank_cb.rst <= tr.rst;
            vif.direction_bank_cb.read_enable <= tr.read_enable;
            vif.direction_bank_cb.write_enable <= tr.write_enable;
            vif.direction_bank_cb.write_address <= tr.write_address;
            vif.direction_bank_cb.read_address <= tr.read_address;
            vif.direction_bank_cb.write_data <= tr.write_data;

            @(vif.direction_bank_cb);

            // The DUT has consumed this transaction. Drive an idle cycle so
            // the previous write is not repeated while waiting for a new item.
            vif.direction_bank_cb.rst <= 1'b0;
            vif.direction_bank_cb.read_enable <= 1'b0;
            vif.direction_bank_cb.write_enable <= 1'b0;

            seq_item_port.item_done();

        end
        
    endtask : run_phase

endclass : direction_bank_driver
