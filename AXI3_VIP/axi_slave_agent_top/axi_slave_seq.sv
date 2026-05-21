class axi_slave_seq extends uvm_sequence #(axi_slave_xtn);
`uvm_object_utils(axi_slave_seq)
	function new(string name = "axi_slave_seq");
		super.new(name);
	endfunction
endclass
