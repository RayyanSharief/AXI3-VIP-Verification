class axi_master_cfg extends uvm_object;
`uvm_object_utils(axi_master_cfg)
	uvm_active_passive_enum is_active= UVM_ACTIVE;
	virtual axi_interface vif;
	function new(string name = "axi_master_cfg");
		super.new(name);
	endfunction
endclass

