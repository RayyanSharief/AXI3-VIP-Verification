class axi_master_agent extends uvm_agent;
`uvm_component_utils(axi_master_agent)

	axi_master_seqr mseqrh;
	axi_master_drv mdrvh;
	axi_master_mon mmonh;
	axi_master_cfg mcfgh;
	
	function new(string name = "axi_master_agent",uvm_component parent);
		super.new(name,parent);
	endfunction
	
	function void build_phase(uvm_phase phase);
		super.build_phase(phase);
		if(!uvm_config_db #(axi_master_cfg)::get(this,"","axi_master_cfg",mcfgh))
			`uvm_fatal(get_type_name(),"getting of master config failed in master agent")

		mmonh=axi_master_mon::type_id::create("mmonh",this);

		if(mcfgh.is_active==UVM_ACTIVE)
		begin
			mseqrh=axi_master_seqr::type_id::create("mseqrh",this);
			mdrvh=axi_master_drv::type_id::create("mdrvh",this);			
		end
	endfunction

	function void connect_phase(uvm_phase phase);
		super.connect_phase(phase);

		if(mcfgh.is_active==UVM_ACTIVE)
			mdrvh.seq_item_port.connect(mseqrh.seq_item_export);
	endfunction
endclass

