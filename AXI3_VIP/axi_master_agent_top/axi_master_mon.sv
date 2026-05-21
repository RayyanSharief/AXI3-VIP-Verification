class axi_master_mon extends uvm_monitor;
`uvm_component_utils(axi_master_mon)

	virtual axi_interface.MASTER_MON mvif;
	axi_master_cfg mcfgh;

	axi_master_xtn xtn,xtn1,xtn2,xtn3,xtn4;
	axi_master_xtn q1[$], q2[$];

	semaphore sem_awdc=new();
	semaphore sem_wdrc=new();
	semaphore sem_wdc=new(1);
	semaphore sem_awc=new(1);
	semaphore sem_wrc=new(1);

	semaphore sem_ardc=new();
	semaphore sem_arc=new(1);
	semaphore sem_rdc=new(1);
	static int pkt_sent;
	
	uvm_analysis_port #(axi_master_xtn) master_mon_port;
	
	function new(string name = "axi_master_mon",uvm_component parent);
		super.new(name,parent);
		master_mon_port=new("master_mon_port",this);
	endfunction

	function void build_phase(uvm_phase phase);
		super.build_phase(phase);
		if(!uvm_config_db #(axi_master_cfg)::get(this,"","axi_master_cfg",mcfgh))
			`uvm_fatal(get_type_name(),"getting of master config failed in master mon")
	endfunction

	function void connect_phase(uvm_phase phase);
		super.connect_phase(phase);
		mvif=mcfgh.vif;
	endfunction

	task run_phase(uvm_phase phase);
		super.run_phase(phase);
		forever 
		begin
			collect_data();
		end
	endtask

	task collect_data;
		fork
			begin //AW
				sem_awc.get(1);
				collect_AW();
				sem_awdc.put(1);
				sem_awc.put(1);
			end

			begin //W
				sem_awdc.get(1);
				sem_wdc.get(1);
				collect_W(q1.pop_front());
				sem_wdc.put(1);
				sem_wdrc.put(1);
			end

			begin //B
				sem_wdrc.get(1);
				sem_wrc.get(1);
				collect_B();
				sem_wrc.put(1);
			end

			begin //AR
				sem_arc.get(1);
				collect_AR();
				sem_arc.put(1);
				sem_ardc.put(1);

			end

			begin //R
				sem_ardc.get(1);
				sem_rdc.get(1);
				collect_R(q2.pop_front());
				sem_rdc.put(1);
			end

		join_any

	endtask

	task collect_AW();
		xtn=axi_master_xtn::type_id::create("xtn");
		wait(mvif.master_mon_cb.awvalid && mvif.master_mon_cb.awready)
		xtn.awvalid=mvif.master_mon_cb.awvalid;
		xtn.awaddr=mvif.master_mon_cb.awaddr;
		xtn.awsize=mvif.master_mon_cb.awsize;
		xtn.awid=mvif.master_mon_cb.awid;
		xtn.awlen=mvif.master_mon_cb.awlen;
		xtn.awburst=mvif.master_mon_cb.awburst;
		q1.push_back(xtn);
		master_mon_port.write(xtn);
		pkt_sent++;
		`uvm_info("MASTER_MON",$sformatf("printing from the master monitor collect_AW \n %s",xtn.sprint()),UVM_LOW)

		@(mvif.master_mon_cb);	
	endtask

	task collect_W(axi_master_xtn xtn);
		xtn1=axi_master_xtn::type_id::create("xtn1");
		xtn1=xtn;
		xtn.cal_addr();
		xtn1.wdata=new[xtn.awlen+1];
		xtn1.wstrb=new[xtn.wdata.size()];
		foreach(xtn1.wdata[i])
		begin
			wait(mvif.master_mon_cb.wvalid && mvif.master_mon_cb.wready)
			xtn1.wstrb[i]=mvif.master_mon_cb.wstrb;
			if(mvif.master_mon_cb.wstrb==15)
				xtn1.wdata[i]=mvif.master_mon_cb.wdata;
			if(mvif.master_mon_cb.wstrb==8)
				xtn1.wdata[i]=mvif.master_mon_cb.wdata[31:24];
			if(mvif.master_mon_cb.wstrb==4)
				xtn1.wdata[i]=mvif.master_mon_cb.wdata[23:16];
			if(mvif.master_mon_cb.wstrb==2)
				xtn1.wdata[i]=mvif.master_mon_cb.wdata[15:8];
			if(mvif.master_mon_cb.wstrb==1)
				xtn1.wdata[i]=mvif.master_mon_cb.wdata[7:0];
			if(mvif.master_mon_cb.wstrb==7)
				xtn1.wdata[i]=mvif.master_mon_cb.wdata[23:0];
			if(mvif.master_mon_cb.wstrb==14)
				xtn1.wdata[i]=mvif.master_mon_cb.wdata[31:8];
			if(mvif.master_mon_cb.wstrb==12)
				xtn1.wdata[i]=mvif.master_mon_cb.wdata[31:16];
			if(mvif.master_mon_cb.wstrb==3)
				xtn1.wdata[i]=mvif.master_mon_cb.wdata[15:0];	
			xtn1.wid=mvif.master_mon_cb.wid;
			xtn1.wlast=mvif.master_mon_cb.wlast;
			xtn1.wvalid=mvif.master_mon_cb.wvalid;	
			@(mvif.master_mon_cb);		
		end
		master_mon_port.write(xtn1);

		pkt_sent++;
		`uvm_info("MASTER_MON",$sformatf("printing from the master monitor collect_W \n %s",xtn1.sprint()),UVM_LOW)
	endtask
	
	task collect_B();
		xtn2=axi_master_xtn::type_id::create("xtn2");
		wait(mvif.master_mon_cb.bvalid && mvif.master_mon_cb.bready)
		xtn2.bresp=mvif.master_mon_cb.bresp;
		master_mon_port.write(xtn2);

		pkt_sent++;
		`uvm_info("MASTER_MON",$sformatf("printing from the master monitor collect_B \n %s",xtn2.sprint()),UVM_LOW)
		@(mvif.master_mon_cb);			
	endtask
	
	task collect_AR();
		xtn3=axi_master_xtn::type_id::create("xtn3");
		wait(mvif.master_mon_cb.arvalid && mvif.master_mon_cb.arready)
		xtn3.arvalid=mvif.master_mon_cb.arvalid;
		xtn3.araddr=mvif.master_mon_cb.araddr;
		xtn3.arsize=mvif.master_mon_cb.arsize;
		xtn3.arid=mvif.master_mon_cb.arid;
		xtn3.arlen=mvif.master_mon_cb.arlen;
		xtn3.arburst=mvif.master_mon_cb.arburst;
		q2.push_back(xtn3);

		@(mvif.master_mon_cb);	
		master_mon_port.write(xtn3);
		
		pkt_sent++;
		`uvm_info("MASTER_MON",$sformatf("printing from the master monitor collect_AR \n %s",xtn3.sprint()),UVM_LOW)
	endtask

	task collect_R(axi_master_xtn xtn);
		xtn4=axi_master_xtn::type_id::create("xtn4");
		xtn4=xtn;
		xtn4.rdata=new[xtn4.arlen+1];
		xtn4.rresp=new[xtn4.arlen+1];
		foreach(xtn4.rdata[i])
		begin
			wait(mvif.master_mon_cb.rvalid && mvif.master_mon_cb.rready)
			xtn4.rvalid=mvif.master_mon_cb.rvalid;
			xtn4.rid=mvif.master_mon_cb.rid;
			xtn4.rready=mvif.master_mon_cb.rready;
			xtn4.rdata[i]=mvif.master_mon_cb.rdata;
			xtn4.rresp[i]=mvif.master_mon_cb.rresp;
			
			if(i==(xtn4.rdata.size-1))
			begin
				xtn4.rlast=mvif.master_mon_cb.rlast;
			end
			
			$display("the r-last value= %d",mvif.master_mon_cb.rlast);
			@(mvif.master_mon_cb);
			master_mon_port.write(xtn4);

			pkt_sent++;
			`uvm_info("MASTER_MON",$sformatf("printing from the master monitor collect_R \n %s",xtn4.sprint()),UVM_LOW)
		end
	endtask


endclass

