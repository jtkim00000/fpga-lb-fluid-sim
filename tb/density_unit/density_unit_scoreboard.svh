class density_unit_scoreboard extends uvm_scoreboard;
    `uvm_component_utils(density_unit_scoreboard)

    uvm_analysis_imp #(density_unit_item, density_unit_scoreboard) ap_imp;


    logic [63:0] expected_rho;
    logic [3:0] expected_out_address = '0;
    logic expected_out_valid = 1'b0;
    int unsigned check_count = 0;
    int unsigned result_count = 0;
    int unsigned mismatch_count = 0;

    localparam int ADD_LATENCY   = 12;
    localparam int TOTAL_LATENCY = 4 * ADD_LATENCY;

    logic [3:0] address_delay [0:TOTAL_LATENCY-1];
    logic valid_delay [0:TOTAL_LATENCY-1];
    logic [63:0] rho_delay [0:TOTAL_LATENCY-1];

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction : new

    // Calculate one cell immediately; timing is modeled by rho_delay.
    function automatic logic [63:0] calculate_density(
        input logic [63:0] read_data [0:8]
    );
        return $realtobits(
            (
                (($bitstoreal(read_data[0]) + $bitstoreal(read_data[1]))
                 + ($bitstoreal(read_data[2]) + $bitstoreal(read_data[3])))
                +
                (($bitstoreal(read_data[4]) + $bitstoreal(read_data[5]))
                 + ($bitstoreal(read_data[6]) + $bitstoreal(read_data[7])))
            )
            + $bitstoreal(read_data[8])
        );
    endfunction : calculate_density

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        ap_imp = new("ap_imp", this);
        if (density_unit_item#()::NX != 3 || density_unit_item#()::NY != 3)
            `uvm_fatal("DENSITY_GRID_SIZE", "This scoreboard is configured for a 3x3 grid")

        for (int i = 0; i < TOTAL_LATENCY; i++) begin
            valid_delay[i] = 1'b0;
            address_delay[i] = '0;
            rho_delay[i] = '0;
        end
    endfunction : build_phase

    virtual function void write(density_unit_item tr);

        // The #1step monitor samples old outputs. Compare before shifting.
        expected_rho = rho_delay[TOTAL_LATENCY-1];
        expected_out_address = address_delay[TOTAL_LATENCY-1];
        expected_out_valid = !tr.rst && valid_delay[TOTAL_LATENCY-1];

        check_count++;
        if (tr.out_valid !== expected_out_valid) begin
            mismatch_count++;
            `uvm_error("DENSITY_OUT_VALID", "outvalid mismatch")
        end

        if ((expected_out_valid === 1'b1) && (tr.out_valid === 1'b1)) begin
            result_count++;

            check_count++;
            if (tr.rho !== expected_rho) begin
                mismatch_count++;
                `uvm_error("DENSITY_MISMATCH", "rho mismatch")
            end

            check_count++;
            if (tr.out_address !== expected_out_address) begin
                mismatch_count++;
                `uvm_error("DENSITY_ADDRESS", "out_address mismatch")
            end
        end

        if(tr.rst) begin
            for(int i = 0; i < TOTAL_LATENCY; i++) begin
                valid_delay[i] = 1'b0;
                address_delay[i] = '0;
                rho_delay[i] = '0;
            end
        end
        else begin
            for (int i = TOTAL_LATENCY-1; i > 0; i--) begin
                address_delay[i] = address_delay[i-1];
                valid_delay[i] = valid_delay[i-1];
                rho_delay[i] = rho_delay[i-1];
            end

            valid_delay[0] = tr.in_valid;
            address_delay[0] = tr.cell_address;
            rho_delay[0] = '0;
            if (tr.in_valid)
                rho_delay[0] = calculate_density(tr.read_data);
        end

    endfunction : write

    virtual function void report_phase(uvm_phase phase);
        super.report_phase(phase);
        `uvm_info("density_unit_SUMMARY",
            $sformatf("Checks: %0d, results: %0d, mismatches: %0d", check_count, result_count, mismatch_count), UVM_LOW)
        if (result_count == 0)
            `uvm_error("density_unit_NO_CHECKS", "No valid density_unit results were checked")
    endfunction : report_phase

endclass : density_unit_scoreboard
