class direction_bank_monitor extends uvm_monitor;
    `uvm_component_utils(direction_bank_monitor)

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction : new

    virtual direction_bank_if.MONITOR vif;

    uvm_analysis_port #(direction_bank_item) mon_analysis_port;

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);

        mon_analysis_port = new("mon_analysis_port", this);

        if(!uvm_config_db #(virtual direction_bank_if.MONITOR)::get(this, "", "vif", vif)) begin
            `uvm_fatal(get_type_name(), "Didn't get handle to virtual interface direction_bank_if")
        end
    endfunction : build_phase

    virtual task run_phase(uvm_phase phase);
        direction_bank_item tr;

        if(vif == null)
            return;

        forever begin
            @(vif.direction_bank_cbm);

            tr = direction_bank_item::type_id::create("tr", this);

            tr.rst = vif.direction_bank_cbm.rst;
            tr.read_enable = vif.direction_bank_cbm.read_enable;
            tr.read_valid = vif.direction_bank_cbm.read_valid;
            tr.write_enable = vif.direction_bank_cbm.write_enable;
            tr.write_address = vif.direction_bank_cbm.write_address;
            tr.read_address = vif.direction_bank_cbm.read_address;
            tr.write_data = vif.direction_bank_cbm.write_data;
            tr.read_data = vif.direction_bank_cbm.read_data;

            mon_analysis_port.write(tr);
        end

    endtask : run_phase

endclass : direction_bank_monitor
