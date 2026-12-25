class density_unit_driver extends uvm_driver #(density_unit_item);
    `uvm_component_utils(density_unit_driver)

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction : new

    virtual density_unit_if #(3, 3).TEST vif;

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if(!uvm_config_db #(virtual density_unit_if #(3, 3).TEST)::get(this, "", "vif", vif)) begin
            `uvm_fatal(get_type_name(), "Didn't get handle to virtual interface density_unit_if")
        end
    endfunction : build_phase

    virtual task run_phase(uvm_phase phase);
        density_unit_item tr;

        // Give every FP core at least two reset edges, followed by an
        // input-invalid clock after reset release.
        @(vif.density_unit_cb);
        vif.density_unit_cb.rst <= 1'b1;
        vif.density_unit_cb.in_valid <= 1'b0;
        repeat (2) @(vif.density_unit_cb);
        vif.density_unit_cb.rst <= 1'b0;
        @(vif.density_unit_cb);

        forever begin
            seq_item_port.get_next_item(tr);

            @(vif.density_unit_cb);
            vif.density_unit_cb.rst <= tr.rst;
            vif.density_unit_cb.in_valid <= tr.in_valid && !tr.rst;
            vif.density_unit_cb.cell_address <= tr.cell_address;
            vif.density_unit_cb.read_data <= tr.read_data;

            if (tr.rst) begin
                repeat (2) @(vif.density_unit_cb);
                vif.density_unit_cb.rst <= 1'b0;
                @(vif.density_unit_cb);
            end
            else begin
                @(vif.density_unit_cb);
                // One sampled input per item; idle while waiting for another.
                vif.density_unit_cb.in_valid <= 1'b0;
            end

            seq_item_port.item_done();

        end
        
    endtask : run_phase

endclass : density_unit_driver
