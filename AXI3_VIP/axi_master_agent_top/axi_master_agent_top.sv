class axi_master_agent_top extends uvm_env;
`uvm_component_utils(axi_master_agent_top)

	axi_master_agent magth[];
	axi_env_cfg cfgh;
	
	function new(string name = "axi_master_agent_top",uvm_component parent);
		super.new(name,parent);
	endfunction
	
	function void build_phase(uvm_phase phase);
		super.build_phase(phase);
		if(!uvm_config_db #(axi_env_cfg)::get(this,"","axi_env_cfg",cfgh))
			`uvm_fatal(get_type_name(),"getting of env config failed in master agent top")
		magth=new[cfgh.no_of_masters];

		foreach(magth[i])
		begin
			magth[i]=axi_master_agent::type_id::create($sformatf("magth[%0d]",i),this);
			uvm_config_db #(axi_master_cfg)::set(this,$sformatf("magth[%0d]*",i),"axi_master_cfg",cfgh.mcfgh[i]);
		end
	endfunction
endclass

