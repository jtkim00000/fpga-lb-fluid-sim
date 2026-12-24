class streaming_engine_scoreboard extends uvm_scoreboard;
    `uvm_component_utils(streaming_engine_scoreboard)

    uvm_analysis_imp #(streaming_engine_item, streaming_engine_scoreboard) ap_imp;

    // This checker is intentionally for a 3x3 periodic grid:
    //       0 1 2
    //       3 4 5
    //       6 7 8
    // Each case lists source addresses for directions 0 through 8.
    logic [3:0] expected_read_address [0:8];
    logic [3:0] expected_write_address = '0;
    bit have_previous_cycle = 0;
    int unsigned check_count = 0;
    int unsigned mismatch_count = 0;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction : new

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        ap_imp = new("ap_imp", this);
        if (streaming_engine_item#()::NX != 3 || streaming_engine_item#()::NY != 3)
            `uvm_fatal("STREAMING_GRID_SIZE", "This case-table scoreboard requires a 3x3 grid")
    endfunction : build_phase

    virtual function void write(streaming_engine_item tr);
        case (tr.dest_address)
            0: expected_read_address = '{0, 6, 8, 2, 5, 3, 4, 1, 7};
            1: expected_read_address = '{1, 7, 6, 0, 3, 4, 5, 2, 8};
            2: expected_read_address = '{2, 8, 7, 1, 4, 5, 3, 0, 6};
            3: expected_read_address = '{3, 0, 2, 5, 8, 6, 7, 4, 1};
            4: expected_read_address = '{4, 1, 0, 3, 6, 7, 8, 5, 2};
            5: expected_read_address = '{5, 2, 1, 4, 7, 8, 6, 3, 0};
            6: expected_read_address = '{6, 3, 5, 8, 2, 0, 1, 7, 4};
            7: expected_read_address = '{7, 4, 3, 6, 0, 1, 2, 8, 5};
            8: expected_read_address = '{8, 5, 4, 7, 1, 2, 0, 6, 3};
            default: begin
                `uvm_fatal("STREAMING_ADDRESS", "Expected a destination address from 0 to 8")
            end
        endcase

        foreach (expected_read_address[i]) begin
            check_count++;
            if (tr.read_address[i] !== expected_read_address[i]) begin
                mismatch_count++;
                `uvm_error("STREAMING_READ_ADDRESS",
                    $sformatf("Destination %0d, direction %0d: expected=%0d actual=%0d",
                        tr.dest_address, i, expected_read_address[i], tr.read_address[i]))
            end
        end

        check_count++;
        if (tr.read_enable !== (tr.request_valid && !tr.rst)) begin
            mismatch_count++;
            `uvm_error("STREAMING_READ_ENABLE", "read_enable must equal request_valid && !rst")
        end

        check_count++;
        if (tr.write_enable !== (tr.read_valid && !tr.rst)) begin
            mismatch_count++;
            `uvm_error("STREAMING_WRITE_ENABLE", "write_enable must equal read_valid && !rst")
        end

        foreach (tr.write_data[i]) begin
            check_count++;
            if (tr.write_data[i] !== tr.read_data[i]) begin
                mismatch_count++;
                `uvm_error("STREAMING_WRITE_DATA",
                    $sformatf("Direction %0d: expected=%016h actual=%016h",
                        i, tr.read_data[i], tr.write_data[i]))
            end
        end

        // The monitor's #1step samples are from before the current edge.
        // The register output therefore matches the previous sample's inputs.
        if (have_previous_cycle) begin
            check_count++;
            if (tr.write_address !== expected_write_address) begin
                mismatch_count++;
                `uvm_error("STREAMING_WRITE_ADDRESS",
                    $sformatf("Expected delayed destination=%0d actual=%0d",
                        expected_write_address, tr.write_address))
            end
        end

        if (tr.rst)
            expected_write_address = '0;
        else if (tr.request_valid)
            expected_write_address = tr.dest_address;

        have_previous_cycle = 1;
    endfunction : write

    virtual function void report_phase(uvm_phase phase);
        super.report_phase(phase);
        `uvm_info("streaming_engine_SUMMARY",
            $sformatf("Checks: %0d, mismatches: %0d", check_count, mismatch_count), UVM_LOW)
        if (check_count == 0)
            `uvm_error("streaming_engine_NO_CHECKS", "No streaming_engine results were checked")
    endfunction : report_phase

endclass : streaming_engine_scoreboard
