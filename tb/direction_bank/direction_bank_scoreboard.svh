class direction_bank_scoreboard extends uvm_scoreboard;
    `uvm_component_utils(direction_bank_scoreboard)

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction : new

    uvm_analysis_imp #(direction_bank_item, direction_bank_scoreboard) ap_imp;

    logic [63:0] expected_data;
    bit          expected_valid = 0;
    int unsigned check_count = 0;
    int unsigned mismatch_count = 0;
    typedef logic signed [63:0] data_t;
    typedef bit [11:0] addr_t;

    typedef data_t bank_t [addr_t];

    bank_t reference_memory [0:8];

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        ap_imp = new("ap_imp", this);
    endfunction : build_phase

    function void write_memory(
        addr_t addr,
        data_t data [0:8]
    );

        foreach(data[i]) begin
            reference_memory[i][addr] = data[i];
        end

    endfunction : write_memory


    function automatic data_array_t read_memory(
        addr_t addr [0:8]
    );

        data_array_t return_memory;

        foreach(addr[i]) begin
            return_memory[i] = reference_memory[i][addr[i]];
        end

        return return_memory;

    endfunction : read_memory

    virtual function void write(direction_bank_item tr);
 
        if (tr.read_valid !== expected_valid) begin

            ++mismatch_count;

            `uvm_error(
                "DIRECTION_BANK_VALID_MISMATCH",
                $sformatf(
                    "Expected valid=%b actual valid=%b",
                    expected_valid, tr.read_valid
                )
            )

        end

        if (tr.read_valid && expected_valid) begin

            foreach(expected_data[i]) begin

                ++check_count;

                if (tr.read_data[i] !== expected_data[i]) begin

                    ++mismatch_count;

                    `uvm_error(
                        "DIRECTION_BANK_MISMATCH",
                        $sformatf(
                            "Bank %0d: expected=%016h actual=%016h",
                            i, expected_data[i], tr.read_data[i]
                        )
                    )

                end

            end

        end

        if (tr.rst) begin
            expected_valid = 0;
            return;
        end

        expected_valid = tr.read_enable;

        if (tr.read_enable) begin
            expected_data = read_memory(tr.read_address);
        end

        if (tr.write_enable) begin
            write_memory(tr.write_address, tr.write_data);
        end

    endfunction : write

    virtual function void report_phase(uvm_phase phase);
        super.report_phase(phase);

        `uvm_info(
            "direction_bank_SUMMARY", 
            $sformatf("Checks: %0d, mismatches: %0d",check_count, mismatch_count),
            UVM_LOW
            )

        if (check_count == 0)
            `uvm_error("direction_bank_NO_CHECKS", "No direction_bank results were checked")
    endfunction : report_phase

endclass : direction_bank_scoreboard