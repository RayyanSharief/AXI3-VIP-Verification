class axi_master_seqr extends uvm_sequencer #(axi_master_xtn);
`uvm_component_utils(axi_master_seqr)
	function new(string name = "axi_master_seqr",uvm_component parent);
		super.new(name,parent);
	endfunction
endclass
