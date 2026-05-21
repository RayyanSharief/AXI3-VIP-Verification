class axi_master_seq extends uvm_sequence #(axi_master_xtn);
`uvm_object_utils(axi_master_seq)
	function new(string name = "axi_master_seq");
		super.new(name);
	endfunction
endclass

class axi_fixed_seq extends axi_master_seq;
`uvm_object_utils(axi_fixed_seq)
	function new(string name = "axi_fixed_seq");
		super.new(name);
	endfunction

	task body();
	repeat(50)
	begin
		req=axi_master_xtn::type_id::create("req");
		start_item(req);
		assert(req.randomize() with{awburst==0;arburst==0;});
		//req.print();
		finish_item(req);
	end	
	endtask
endclass

class axi_increment_seq extends axi_master_seq;
`uvm_object_utils(axi_increment_seq)
	function new(string name = "axi_master_seq");
		super.new(name);
	endfunction

	task body();
	repeat(80)
	begin
		req=axi_master_xtn::type_id::create("req");
		start_item(req);
		assert(req.randomize() with{awburst==1;arburst==1;});
		//req.print();
		finish_item(req);
	end	
	endtask
endclass

class axi_wrap_seq extends axi_master_seq;
`uvm_object_utils(axi_wrap_seq)
	function new(string name = "axi_master_seq");
		super.new(name);
	endfunction

	task body();
	repeat(50)
	begin
		req=axi_master_xtn::type_id::create("req");
		start_item(req);
		assert(req.randomize() with{awburst==2;arburst==2;});
		//req.print();
		finish_item(req);
	end	
	endtask
endclass

