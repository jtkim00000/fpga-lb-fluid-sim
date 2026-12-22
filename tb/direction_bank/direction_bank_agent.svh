class direction_bank_agent extends uvm_agent;
    `uvm_component_utils(direction_bank_agent)

    direction_bank_driver m_driver;
    direction_bank_monitor m_monitor;
    direction_bank_sequencer m_sequencer;
    direction_bank_coverage m_coverage;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction : new 

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);

        if(get_is_active()) begin
            m_sequencer = direction_bank_sequencer::type_id::create("m_sequencer", this);
            m_driver = direction_bank_driver::type_id::create("m_driver", this);
        end

        m_monitor = direction_bank_monitor::type_id::create("m_monitor", this);
        m_coverage = direction_bank_coverage::type_id::create("m_coverage", this);
    endfunction : build_phase

    virtual function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        if(get_is_active())
            m_driver.seq_item_port.connect(m_sequencer.seq_item_export);

        m_monitor.mon_analysis_port.connect(m_coverage.analysis_export);
    endfunction : connect_phase

endclass : direction_bank_agent

// uvm_config_db #(uvm_active_passive_enum)::set(this, "path_to_agent", "is_active", UVM_PASSIVE);