class streaming_engine_monitor extends uvm_monitor;
    `uvm_component_utils(streaming_engine_monitor)

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction : new

    virtual streaming_engine_if #(3, 3, 64).MONITOR vif;

    uvm_analysis_port #(streaming_engine_item) mon_analysis_port;

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);

        mon_analysis_port = new("mon_analysis_port", this);

        if(!uvm_config_db #(virtual streaming_engine_if #(3, 3, 64).MONITOR)::get(this, "", "vif", vif)) begin
            `uvm_fatal(get_type_name(), "Didn't get handle to virtual interface streaming_engine_if")
        end
    endfunction : build_phase

    virtual task run_phase(uvm_phase phase);
        streaming_engine_item tr;

        if(vif == null)
            return;

        forever begin
            @(vif.streaming_engine_cbm);

            tr = streaming_engine_item::type_id::create("tr", this);

            tr.rst = vif.streaming_engine_cbm.rst;
            tr.dest_address = vif.streaming_engine_cbm.dest_address;
            tr.read_valid = vif.streaming_engine_cbm.read_valid;
            tr.read_data = vif.streaming_engine_cbm.read_data;
            tr.request_valid = vif.streaming_engine_cbm.request_valid;
            tr.read_address = vif.streaming_engine_cbm.read_address;
            tr.read_enable = vif.streaming_engine_cbm.read_enable;
            tr.write_address = vif.streaming_engine_cbm.write_address;
            tr.write_data = vif.streaming_engine_cbm.write_data;
            tr.write_enable = vif.streaming_engine_cbm.write_enable;

            mon_analysis_port.write(tr);
        end

    endtask : run_phase

endclass : streaming_engine_monitor
