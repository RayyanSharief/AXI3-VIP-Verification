class axi_slave_agent_top extends uvm_env;
`uvm_component_utils(axi_slave_agent_top)

	axi_slave_agent sagth[];
	axi_env_cfg cfgh;
	
	function new(string name = "axi_slave_agent_top",uvm_component parent);
		super.new(name,parent);
	endfunction
	
	function void build_phase(uvm_phase phase);
		super.build_phase(phase);
		if(!uvm_config_db #(axi_env_cfg)::get(this,"","axi_env_cfg",cfgh))
			`uvm_fatal(get_type_name(),"getting of env config failed in slave agent top")
		sagth=new[cfgh.no_of_slaves];

		foreach(sagth[i])
		begin
			sagth[i]=axi_slave_agent::type_id::create($sformatf("sagth[%0d]",i),this);
			uvm_config_db #(axi_slave_cfg)::set(this,$sformatf("sagth[%0d]*",i),"axi_slave_cfg",cfgh.scfgh[i]);
		end
	endfunction
endclass

