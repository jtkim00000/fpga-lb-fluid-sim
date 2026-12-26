class velocity_unit_driver extends uvm_driver #(velocity_unit_item);
    `uvm_component_utils(velocity_unit_driver)

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction : new

    virtual velocity_unit_if #(3, 3).TEST vif;

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if(!uvm_config_db #(virtual velocity_unit_if #(3, 3).TEST)::get(this, "", "vif", vif)) begin
            `uvm_fatal(get_type_name(), "Didn't get handle to virtual interface velocity_unit_if")
        end
    endfunction : build_phase

    virtual task run_phase(uvm_phase phase);
        velocity_unit_item tr;

        // Give every FP core at least two reset edges, followed by an
        // input-invalid clock after reset release.
        @(vif.velocity_unit_cb);
        vif.velocity_unit_cb.rst <= 1'b1;
        vif.velocity_unit_cb.rho_valid <= 1'b0;
        vif.velocity_unit_cb.momentum_valid <= 1'b0;
        repeat (2) @(vif.velocity_unit_cb);
        vif.velocity_unit_cb.rst <= 1'b0;
        @(vif.velocity_unit_cb);

        forever begin
            seq_item_port.get_next_item(tr);

            @(vif.velocity_unit_cb);
            vif.velocity_unit_cb.rst <= tr.rst;
            vif.velocity_unit_cb.rho_valid <= tr.rho_valid && !tr.rst;
            vif.velocity_unit_cb.momentum_valid <= tr.momentum_valid && !tr.rst;
            vif.velocity_unit_cb.cell_address <= tr.cell_address;
            vif.velocity_unit_cb.rho <= tr.rho;
            vif.velocity_unit_cb.momentum_x <= tr.momentum_x;
            vif.velocity_unit_cb.momentum_y <= tr.momentum_y;

            if (tr.rst) begin
                repeat (2) @(vif.velocity_unit_cb);
                vif.velocity_unit_cb.rst <= 1'b0;
                @(vif.velocity_unit_cb);
            end
            else begin
                @(vif.velocity_unit_cb);
                // One sampled input per item; idle while waiting for another.
                vif.velocity_unit_cb.momentum_valid <= 1'b0;
                vif.velocity_unit_cb.rho_valid <= 1'b0;
            end

            seq_item_port.item_done();

        end
        
    endtask : run_phase

endclass : velocity_unit_driver
