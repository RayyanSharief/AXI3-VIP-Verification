class axi_slave_seqr extends uvm_sequencer #(axi_master_xtn);
`uvm_component_utils(axi_slave_seqr)
	function new(string name = "axi_slave_seqr",uvm_component parent);
		super.new(name,parent);
	endfunction
endclass
