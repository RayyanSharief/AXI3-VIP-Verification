class axi_master_drv extends uvm_driver #(axi_master_xtn);
`uvm_component_utils(axi_master_drv)

	virtual axi_interface.MASTER_DRV mvif;
	axi_master_cfg mcfgh;
	
	axi_master_xtn xtn;
	axi_master_xtn q1[$], q2[$], q3[$], q4[$], q5[$];
	semaphore sem_awdc=new();
	semaphore sem_wdrc=new();
	semaphore sem_wdc=new(1);
	semaphore sem_awc=new(1);
	semaphore sem_wrc=new(1);

	semaphore sem_ardc=new();
	semaphore sem_arc=new(1);
	semaphore sem_rdc=new(1);

	
	function new(string name = "axi_master_drv",uvm_component parent);
		super.new(name,parent);
	endfunction

	function void build_phase(uvm_phase phase);
		super.build_phase(phase);
		if(!uvm_config_db #(axi_master_cfg)::get(this,"","axi_master_cfg",mcfgh))
			`uvm_fatal(get_type_name(),"getting of master config failed in master drv")
	endfunction

	function void connect_phase(uvm_phase phase);
		super.connect_phase(phase);
		mvif=mcfgh.vif;
	endfunction

	task run_phase(uvm_phase phase);
		super.run_phase(phase);
		forever 
		begin
			seq_item_port.get_next_item(req);
			drive(req);
			req.print();
			seq_item_port.item_done();
		end
	endtask
	
	task drive(axi_master_xtn xtn);
		q1.push_back(xtn);
		q2.push_back(xtn);
		q3.push_back(xtn);
		q4.push_back(xtn);
		q5.push_back(xtn);

		fork
			begin //AW
				sem_awc.get(1);
				drive_AW(q1.pop_front());
				sem_awdc.put(1);
				sem_awc.put(1);
			end

			begin //W
				sem_awdc.get(1);
				sem_wdc.get(1);
				drive_W(q2.pop_front());
				sem_wdc.put(1);
				sem_wdrc.put(1);
			end

			begin //B
				sem_wdrc.get(1);
				sem_wrc.get(1);
				drive_B(q3.pop_front());
				sem_wrc.put(1);
			end

			begin //AR
				sem_arc.get(1);
				drive_AR(q4.pop_front());
				sem_arc.put(1);
				sem_ardc.put(1);

			end

			begin //R
				sem_ardc.get(1);
				sem_rdc.get(1);
				drive_R(q5.pop_front());
				sem_rdc.put(1);
			end

		join_any

	endtask
	
	task drive_AW(axi_master_xtn xtn);
		$display("start of drive_AW");
		mvif.master_drv_cb.awvalid <= 1;
		mvif.master_drv_cb.awaddr <= xtn.awaddr;
		mvif.master_drv_cb.awsize <= xtn.awsize;
		mvif.master_drv_cb.awid <= xtn.awid;
		mvif.master_drv_cb.awlen <= xtn.awlen;
		mvif.master_drv_cb.awburst <= xtn.awburst;

		@(mvif.master_drv_cb);
		wait(mvif.master_drv_cb.awready)
			mvif.master_drv_cb.awvalid <=0;

	//	$display("mid of drive_AW");	
		repeat($urandom_range(1,5))
			@(mvif.master_drv_cb);
		
		$display("end of drive_AW");		
	endtask

	task drive_W(axi_master_xtn xtn);
		$display("start of drive_W");
		foreach(xtn.wdata[i])
		begin
			mvif.master_drv_cb.wdata<= xtn.wdata[i];
			mvif.master_drv_cb.wstrb<= xtn.wstrb[i];			
			mvif.master_drv_cb.wvalid <= 1;
			mvif.master_drv_cb.wid <= xtn.wid;

			if(i==xtn.awlen)				//isnt it if(wdata[i].find_index==xtn.awlen)  ?
				mvif.master_drv_cb.wlast <= 1;
			else
				mvif.master_drv_cb.wlast <= 0;

		
			@(mvif.master_drv_cb);
			wait(mvif.master_drv_cb.wready)
				mvif.master_drv_cb.wvalid <=0;
				mvif.master_drv_cb.wlast <=0; 

		
			repeat($urandom_range(1,5))	//does the delay have to be same in every task.
				@(mvif.master_drv_cb);
		end
		$display("end of drive_W");		
	endtask

	task drive_B(axi_master_xtn xtn);
		$display("start of drive_B");

		mvif.master_drv_cb.bready <=1;

		
		@(mvif.master_drv_cb);
		wait(mvif.master_drv_cb.bvalid)
			mvif.master_drv_cb.bready <=0;

		repeat($urandom_range(1,5))
			@(mvif.master_drv_cb);
		$display("end of drive_B");		
	endtask

	task drive_AR(axi_master_xtn xtn);
		$display("start of drive_AR");
		mvif.master_drv_cb.arvalid <= 1;
		mvif.master_drv_cb.araddr <= xtn.araddr;
		mvif.master_drv_cb.arsize <= xtn.arsize;
		mvif.master_drv_cb.arid <= xtn.arid;
		mvif.master_drv_cb.arlen <= xtn.arlen;
		mvif.master_drv_cb.arburst <= xtn.arburst;

		@(mvif.master_drv_cb);
		wait(mvif.master_drv_cb.arready)
			mvif.master_drv_cb.arvalid <=0;
		
		repeat($urandom_range(1,5))
			@(mvif.master_drv_cb);

		$display("end of drive_AR");		
	endtask

	task drive_R(axi_master_xtn xtn);
		int mem[int];
		$display("start of drive_R");
		xtn.cal_raddr();
		for(int i=0;i<(xtn.arlen+1);i++)
		begin
			mvif.master_drv_cb.rready <=1;

		
			@(mvif.master_drv_cb);
			wait(mvif.master_drv_cb.rvalid)
				mvif.master_drv_cb.rready <=0;

			repeat($urandom_range(1,5))
				@(mvif.master_drv_cb);
		end
		$display("end of drive_R");
		$displayh("master received address: %p",xtn.raddr);
		$displayh("memory received in master driver is %p",mem);				
	endtask

endclass

