class velocity_unit_test extends uvm_test;
    `uvm_component_utils(velocity_unit_test)

    velocity_unit_env m_top_env;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction : new

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        m_top_env = velocity_unit_env::type_id::create("m_top_env", this);
    endfunction : build_phase

    virtual function void end_of_elaboration_phase(uvm_phase phase);
        uvm_top.print_topology();
    endfunction : end_of_elaboration_phase

    virtual task run_phase(uvm_phase phase);
        velocity_unit_sequence m_seq = velocity_unit_sequence::type_id::create("m_seq", this);

        phase.raise_objection(this);
        m_seq.start(m_top_env.m_agent.m_sequencer);
        // The driver leaves in_valid low. Drain 48 pipeline cycles plus
        // an extra monitor sample before ending the test.
        repeat (58) @(m_top_env.m_agent.m_monitor.vif.velocity_unit_cbm);
        phase.drop_objection(this);
    endtask : run_phase

endclass : velocity_unit_test
