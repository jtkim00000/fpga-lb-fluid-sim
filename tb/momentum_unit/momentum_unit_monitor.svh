class momentum_unit_monitor extends uvm_monitor;
    `uvm_component_utils(momentum_unit_monitor)

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction : new

    virtual momentum_unit_if #(3, 3).MONITOR vif;

    uvm_analysis_port #(momentum_unit_item) mon_analysis_port;

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);

        mon_analysis_port = new("mon_analysis_port", this);

        if(!uvm_config_db #(virtual momentum_unit_if #(3, 3).MONITOR)::get(this, "", "vif", vif)) begin
            `uvm_fatal(get_type_name(), "Didn't get handle to virtual interface momentum_unit_if")
        end
    endfunction : build_phase

    virtual task run_phase(uvm_phase phase);
        momentum_unit_item tr;

        if(vif == null)
            return;

        forever begin
            @(vif.momentum_unit_cbm);

            tr = momentum_unit_item::type_id::create("tr", this);

            tr.rst = vif.momentum_unit_cbm.rst;
            tr.in_valid = vif.momentum_unit_cbm.in_valid;
            tr.cell_address = vif.momentum_unit_cbm.cell_address;
            tr.read_data = vif.momentum_unit_cbm.read_data;
            tr.out_valid = vif.momentum_unit_cbm.out_valid;
            tr.out_address = vif.momentum_unit_cbm.out_address;
            tr.momentum_x = vif.momentum_unit_cbm.momentum_x;
            tr.momentum_y = vif.momentum_unit_cbm.momentum_y;

            mon_analysis_port.write(tr);
        end

    endtask : run_phase

endclass : momentum_unit_monitor
