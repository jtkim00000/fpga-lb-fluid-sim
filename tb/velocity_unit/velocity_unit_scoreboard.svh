class velocity_unit_scoreboard extends uvm_scoreboard;
    `uvm_component_utils(velocity_unit_scoreboard)

    uvm_analysis_imp #(velocity_unit_item, velocity_unit_scoreboard) ap_imp;


    logic [63:0] expected_velocity_x;
    logic [63:0] expected_velocity_y;
    logic [3:0] expected_out_address = '0;
    logic expected_out_valid = 1'b0;
    int unsigned check_count = 0;
    int unsigned result_count = 0;
    int unsigned mismatch_count = 0;

    localparam int TOTAL_LATENCY = 57;

    logic [3:0] address_delay [0:TOTAL_LATENCY-1];
    logic valid_delay [0:TOTAL_LATENCY-1];
    logic [63:0] velocity_x_delay [0:TOTAL_LATENCY-1];
    logic [63:0] velocity_y_delay [0:TOTAL_LATENCY-1];

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction : new

    function automatic logic [63:0] calculate_velocity_x(
        input logic [63:0] rho,
        input logic [63:0] momentum_x
    );
        return $realtobits($bitstoreal(momentum_x) / $bitstoreal(rho));

    endfunction : calculate_velocity_x

    function automatic logic [63:0] calculate_velocity_y(
        input logic [63:0] rho,
        input logic [63:0] momentum_y
    );
        return $realtobits($bitstoreal(momentum_y) / $bitstoreal(rho));
        
    endfunction : calculate_velocity_y

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        ap_imp = new("ap_imp", this);
        if (velocity_unit_item#()::NX != 3 || velocity_unit_item#()::NY != 3)
            `uvm_fatal("VELOCITY_GRID_SIZE", "This scoreboard is configured for a 3x3 grid")

        for (int i = 0; i < TOTAL_LATENCY; i++) begin
            valid_delay[i] = 1'b0;
            address_delay[i] = '0;
            velocity_x_delay[i] = '0;
            velocity_y_delay[i] = '0;
        end
    endfunction : build_phase

    virtual function void write(velocity_unit_item tr);

        expected_velocity_x = velocity_x_delay[TOTAL_LATENCY-1];
        expected_velocity_y = velocity_y_delay[TOTAL_LATENCY-1];
        expected_out_address = address_delay[TOTAL_LATENCY-1];
        expected_out_valid = !tr.rst && valid_delay[TOTAL_LATENCY-1];

        check_count++;
        if (tr.out_valid !== expected_out_valid) begin
            mismatch_count++;
            `uvm_error("VELOCITY'_OUT_VALID", "outvalid mismatch")
        end

        if ((expected_out_valid === 1'b1) && (tr.out_valid === 1'b1)) begin
            result_count++;

            check_count++;
            if (tr.velocity_x !== expected_velocity_x) begin
                mismatch_count++;
                `uvm_error("VELOCITY_MISMATCH", "velocity_x mismatch")
            end

            check_count++;
            if (tr.velocity_y !== expected_velocity_y) begin
                mismatch_count++;
                `uvm_error("VELOCITY_MISMATCH", "velocity_y mismatch")
            end

            check_count++;
            if (tr.out_address !== expected_out_address) begin
                mismatch_count++;
                `uvm_error("VELOCITY_ADDRESS", "out_address mismatch")
            end
        end

        if(tr.rst) begin
            for(int i = 0; i < TOTAL_LATENCY; i++) begin
                valid_delay[i] = 1'b0;
                address_delay[i] = '0;
                velocity_x_delay[i] = '0;
                velocity_y_delay[i] = '0;
            end
        end
        else begin
            for (int i = TOTAL_LATENCY-1; i > 0; i--) begin
                address_delay[i] = address_delay[i-1];
                valid_delay[i] = valid_delay[i-1];
                velocity_x_delay[i] = velocity_x_delay[i-1];
                velocity_y_delay[i] = velocity_y_delay[i-1];
            end

            valid_delay[0] = tr.momentum_valid && tr.rho_valid && !tr.rst;
            address_delay[0] = tr.cell_address;
            velocity_x_delay[0] = '0;
            velocity_y_delay[0] = '0;
            if (tr.momentum_valid && tr.rho_valid) begin
                velocity_x_delay[0] = calculate_velocity_x(tr.rho, tr.momentum_x);
                velocity_y_delay[0] = calculate_velocity_y(tr.rho, tr.momentum_y);
            end
        end

    endfunction : write

    virtual function void report_phase(uvm_phase phase);
        super.report_phase(phase);
        `uvm_info("velocity_unit_SUMMARY",
            $sformatf("Checks: %0d, results: %0d, mismatches: %0d", check_count, result_count, mismatch_count), UVM_LOW)
        if (result_count == 0)
            `uvm_error("velocity_unit_NO_CHECKS", "No valid velocity_unit results were checked")
    endfunction : report_phase

endclass : velocity_unit_scoreboard
