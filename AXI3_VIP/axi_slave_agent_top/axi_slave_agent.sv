class axi_slave_agent extends uvm_agent;
`uvm_component_utils(axi_slave_agent)

	axi_slave_seqr sseqrh;
	axi_slave_drv sdrvh;
	axi_slave_mon smonh;
	axi_slave_cfg scfgh;
	
	function new(string name = "axi_slave_agent",uvm_component parent);
		super.new(name,parent);
	endfunction
	
	function void build_phase(uvm_phase phase);
		super.build_phase(phase);
		if(!uvm_config_db #(axi_slave_cfg)::get(this,"","axi_slave_cfg",scfgh))
			`uvm_fatal(get_type_name(),"getting of slave config failed in slave agent")

		smonh=axi_slave_mon::type_id::create("smonh",this);

		if(scfgh.is_active==UVM_ACTIVE)
		begin
			sseqrh=axi_slave_seqr::type_id::create("sseqrh",this);
			sdrvh=axi_slave_drv::type_id::create("sdrvh",this);			
		end
	endfunction

	function void connect_phase(uvm_phase phase);
		super.connect_phase(phase);

		if(scfgh.is_active==UVM_ACTIVE)
			sdrvh.seq_item_port.connect(sseqrh.seq_item_export);
	endfunction
endclass

