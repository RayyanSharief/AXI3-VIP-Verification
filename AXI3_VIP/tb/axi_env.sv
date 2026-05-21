class axi_env extends uvm_env;
`uvm_component_utils(axi_env)

	axi_master_agent_top mtoph;
	axi_slave_agent_top stoph;
	axi_sb sbh;
	axi_env_cfg cfgh;
	
	function new(string name = "axi_env",uvm_component parent);
		super.new(name,parent);
	endfunction
	
	function void build_phase(uvm_phase phase);
		super.build_phase(phase);
		if(!uvm_config_db #(axi_env_cfg)::get(this,"","axi_env_cfg",cfgh))
			`uvm_fatal(get_type_name(),"getting of env config failed in master agent top")
		if(cfgh.no_of_masters!=0)
		begin
			mtoph=axi_master_agent_top::type_id::create("mtoph",this);
		end

		if(cfgh.no_of_slaves!=0)
		begin
			stoph=axi_slave_agent_top::type_id::create("stoph",this);
		end

		if(cfgh.has_sb)
		begin
			sbh=axi_sb::type_id::create("sbh",this);
		end

	endfunction

	function void connect_phase(uvm_phase phase);
		super.connect_phase(phase);

		if(cfgh.has_sb)
			begin
				for(int i=0;i<cfgh.no_of_masters;i++)
				begin
					mtoph.magth[0].mmonh.master_mon_port.connect(sbh.mfifoh[0].analysis_export);
				end
				for(int i=0;i<cfgh.no_of_slaves;i++)
				begin
			 		stoph.sagth[0].smonh.slave_mon_port.connect(sbh.sfifoh[0].analysis_export);
				end
               		end	
	endfunction

endclass

