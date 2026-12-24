class streaming_engine_agent extends uvm_agent;
    `uvm_component_utils(streaming_engine_agent)

    streaming_engine_driver m_driver;
    streaming_engine_monitor m_monitor;
    streaming_engine_sequencer m_sequencer;
    streaming_engine_coverage m_coverage;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction : new 

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);

        if(get_is_active()) begin
            m_sequencer = streaming_engine_sequencer::type_id::create("m_sequencer", this);
            m_driver = streaming_engine_driver::type_id::create("m_driver", this);
        end

        m_monitor = streaming_engine_monitor::type_id::create("m_monitor", this);
        m_coverage = streaming_engine_coverage::type_id::create("m_coverage", this);
    endfunction : build_phase

    virtual function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        if(get_is_active())
            m_driver.seq_item_port.connect(m_sequencer.seq_item_export);

        m_monitor.mon_analysis_port.connect(m_coverage.analysis_export);
    endfunction : connect_phase

endclass : streaming_engine_agent

// uvm_config_db #(uvm_active_passive_enum)::set(this, "path_to_agent", "is_active", UVM_PASSIVE);