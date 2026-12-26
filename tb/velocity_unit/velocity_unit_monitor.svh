class velocity_unit_monitor extends uvm_monitor;
    `uvm_component_utils(velocity_unit_monitor)

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction : new

    virtual velocity_unit_if #(3, 3).MONITOR vif;

    uvm_analysis_port #(velocity_unit_item) mon_analysis_port;

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);

        mon_analysis_port = new("mon_analysis_port", this);

        if(!uvm_config_db #(virtual velocity_unit_if #(3, 3).MONITOR)::get(this, "", "vif", vif)) begin
            `uvm_fatal(get_type_name(), "Didn't get handle to virtual interface velocity_unit_if")
        end
    endfunction : build_phase

    virtual task run_phase(uvm_phase phase);
        velocity_unit_item tr;

        if(vif == null)
            return;

        forever begin
            @(vif.velocity_unit_cbm);

            tr = velocity_unit_item::type_id::create("tr", this);

            tr.rst = vif.velocity_unit_cbm.rst;
            tr.rho_valid = vif.velocity_unit_cbm.rho_valid;
            tr.momentum_valid = vif.velocity_unit_cbm.momentum_valid;
            tr.cell_address = vif.velocity_unit_cbm.cell_address;
            tr.rho = vif.velocity_unit_cbm.rho;
            tr.momentum_x = vif.velocity_unit_cbm.momentum_x;
            tr.momentum_y = vif.velocity_unit_cbm.momentum_y;
            tr.out_valid = vif.velocity_unit_cbm.out_valid;
            tr.out_address = vif.velocity_unit_cbm.out_address;
            tr.velocity_x = vif.velocity_unit_cbm.velocity_x;
            tr.velocity_y = vif.velocity_unit_cbm.velocity_y;

            mon_analysis_port.write(tr);
        end

    endtask : run_phase

endclass : velocity_unit_monitor
