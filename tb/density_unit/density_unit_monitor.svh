class density_unit_monitor extends uvm_monitor;
    `uvm_component_utils(density_unit_monitor)

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction : new

    virtual density_unit_if #(3, 3).MONITOR vif;

    uvm_analysis_port #(density_unit_item) mon_analysis_port;

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);

        mon_analysis_port = new("mon_analysis_port", this);

        if(!uvm_config_db #(virtual density_unit_if #(3, 3).MONITOR)::get(this, "", "vif", vif)) begin
            `uvm_fatal(get_type_name(), "Didn't get handle to virtual interface density_unit_if")
        end
    endfunction : build_phase

    virtual task run_phase(uvm_phase phase);
        density_unit_item tr;

        if(vif == null)
            return;

        forever begin
            @(vif.density_unit_cbm);

            tr = density_unit_item::type_id::create("tr", this);

            tr.rst = vif.density_unit_cbm.rst;
            tr.in_valid = vif.density_unit_cbm.in_valid;
            tr.cell_address = vif.density_unit_cbm.cell_address;
            tr.read_data = vif.density_unit_cbm.read_data;
            tr.out_valid = vif.density_unit_cbm.out_valid;
            tr.out_address = vif.density_unit_cbm.out_address;
            tr.rho = vif.density_unit_cbm.rho;

            mon_analysis_port.write(tr);
        end

    endtask : run_phase

endclass : density_unit_monitor
