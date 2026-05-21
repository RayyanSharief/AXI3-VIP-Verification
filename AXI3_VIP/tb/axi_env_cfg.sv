class axi_env_cfg extends uvm_object;
`uvm_object_utils(axi_env_cfg)
	int no_of_masters;
	int no_of_slaves;
	bit has_sb;
	axi_master_cfg mcfgh[];
	axi_slave_cfg scfgh[];
	
	function new(string name = "axi_env_cfg");
		super.new(name);
	endfunction
endclass
