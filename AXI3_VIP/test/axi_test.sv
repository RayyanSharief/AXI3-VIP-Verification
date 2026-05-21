class axi_test extends uvm_test;
`uvm_component_utils(axi_test)

	axi_env envh;
	axi_env_cfg cfgh;
	axi_master_cfg mcfgh[];
	axi_slave_cfg scfgh[];
	int no_of_masters=1;
	int no_of_slaves=1;
	bit has_sb=1;	
	
	function new(string name = "axi_test",uvm_component parent);
		super.new(name,parent);
	endfunction
	
	function void build_phase(uvm_phase phase);
		super.build_phase(phase);
		cfgh=axi_env_cfg::type_id::create("cfgh");

		if(no_of_masters!=0)
		begin
			cfgh.no_of_masters=no_of_masters;
			mcfgh=new[no_of_masters];
			foreach(mcfgh[i])
			begin
				mcfgh[i]=axi_master_cfg::type_id::create($sformatf("mcfgh[%0d]",i));
				mcfgh[i].is_active=UVM_ACTIVE;
				if(!uvm_config_db #(virtual axi_interface)::get(this,"","axi_iff",mcfgh[i].vif))
					`uvm_fatal(get_type_name(),$sformatf("getting of master vif [%0d] failed in test class",i))
			end
			cfgh.mcfgh=mcfgh;	
		end

		if(no_of_slaves!=0)
		begin
			cfgh.no_of_slaves=no_of_slaves;
			scfgh=new[no_of_slaves];
			foreach(scfgh[i])
			begin
				scfgh[i]=axi_slave_cfg::type_id::create($sformatf("scfgh[%0d]",i));
				scfgh[i].is_active=UVM_ACTIVE;
				if(!uvm_config_db #(virtual axi_interface)::get(this,"","axi_iff",scfgh[i].vif))
					`uvm_fatal(get_type_name(),$sformatf("getting of slave vif [%0d] failed in test class",i))
			end
			cfgh.scfgh=scfgh;
		end
		cfgh.has_sb=has_sb;

		uvm_config_db #(axi_env_cfg)::set(this,"*","axi_env_cfg",cfgh);

		envh=axi_env::type_id::create("envh",this);
	endfunction
	
	function void end_of_elaboration_phase(uvm_phase phase);
		super.end_of_elaboration_phase(phase);
		uvm_top.print_topology;
	endfunction
endclass

class axi_fixed_test extends axi_test;
	`uvm_component_utils(axi_fixed_test)
	
	axi_fixed_seq fseqh;

	function new(string name = "axi_fixed_test",uvm_component parent);
		super.new(name,parent);
	endfunction

	function void build_phase(uvm_phase phase);
		super.build_phase(phase);		
	endfunction

	task run_phase(uvm_phase phase);
		fseqh=axi_fixed_seq::type_id::create("fseqh");
		phase.raise_objection(this);
		fork
			foreach(envh.mtoph.magth[i])
				fseqh.start(envh.mtoph.magth[i].mseqrh);
		join
		#4000;
		phase.drop_objection(this);	
	endtask
endclass

class axi_increment_test extends axi_test;
	`uvm_component_utils(axi_increment_test)
	
	axi_increment_seq iseqh;

	function new(string name = "axi_increment_test",uvm_component parent);
		super.new(name,parent);
	endfunction

	function void build_phase(uvm_phase phase);
		super.build_phase(phase);		
	endfunction

	task run_phase(uvm_phase phase);
		iseqh=axi_increment_seq::type_id::create("iseqh");
		phase.raise_objection(this);
		fork
			foreach(envh.mtoph.magth[i])
				iseqh.start(envh.mtoph.magth[i].mseqrh);
		join
		#4000;
		phase.drop_objection(this);	
	endtask
endclass

class axi_wrap_test extends axi_test;
	`uvm_component_utils(axi_wrap_test)
	
	axi_wrap_seq wseqh;

	function new(string name = "axi_wrap_test",uvm_component parent);
		super.new(name,parent);
	endfunction

	function void build_phase(uvm_phase phase);
		super.build_phase(phase);		
	endfunction

	task run_phase(uvm_phase phase);
		wseqh=axi_wrap_seq::type_id::create("wseqh");
		phase.raise_objection(this);
		fork
			foreach(envh.mtoph.magth[i])
				wseqh.start(envh.mtoph.magth[i].mseqrh);
		join
		#4000;
		phase.drop_objection(this);	
	endtask
endclass


