class streaming_engine_driver extends uvm_driver #(streaming_engine_item);
    `uvm_component_utils(streaming_engine_driver)

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction : new

    virtual streaming_engine_if #(3, 3, 64).TEST vif;

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if(!uvm_config_db #(virtual streaming_engine_if #(3, 3, 64).TEST)::get(this, "", "vif", vif)) begin
            `uvm_fatal(get_type_name(), "Didn't get handle to virtual interface streaming_engine_if")
        end
    endfunction : build_phase

    virtual task run_phase(uvm_phase phase);
        streaming_engine_item tr;

        forever begin
            seq_item_port.get_next_item(tr);

            @(vif.streaming_engine_cb);
            vif.streaming_engine_cb.rst <= tr.rst;
            vif.streaming_engine_cb.dest_address <= tr.dest_address;
            vif.streaming_engine_cb.read_valid <= tr.read_valid;
            vif.streaming_engine_cb.read_data <= tr.read_data;
            vif.streaming_engine_cb.request_valid <= tr.request_valid;

            @(vif.streaming_engine_cb);

            vif.streaming_engine_cb.rst <= 1'b0;
            vif.streaming_engine_cb.request_valid <= 1'b0;
            vif.streaming_engine_cb.read_valid <= 1'b0;

            seq_item_port.item_done();

        end
        
    endtask : run_phase

endclass : streaming_engine_driver
