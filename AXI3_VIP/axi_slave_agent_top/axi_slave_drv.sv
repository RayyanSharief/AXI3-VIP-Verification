class axi_slave_drv extends uvm_driver #(axi_master_xtn);
`uvm_component_utils(axi_slave_drv)

	virtual axi_interface.SLAVE_DRV svif;
	axi_slave_cfg scfgh;

	axi_master_xtn xtn, xtn1;
	axi_master_xtn q1[$], q2[$], q3[$];
	int count, ending;

	semaphore sem_awcd=new();
	semaphore sem_wdrp=new();
	semaphore sem_awaddr=new(1);
	semaphore sem_awdata=new(1);
	semaphore sem_wrp=new(1);
	semaphore sem_awrp=new(1);

	semaphore sem_radc=new();
	semaphore sem_rac=new(1);
	semaphore sem_rdc=new(1);


	function new(string name = "axi_slave_drv",uvm_component parent);
		super.new(name,parent);
	endfunction

	function void build_phase(uvm_phase phase);
		super.build_phase(phase);
		if(!uvm_config_db #(axi_slave_cfg)::get(this,"","axi_slave_cfg",scfgh))
			`uvm_fatal(get_type_name(),"getting of slave config failed in slave drv")
	endfunction

	function void connect_phase(uvm_phase phase);
		super.connect_phase(phase);
		svif=scfgh.vif;
	endfunction

	task run_phase(uvm_phase phase);
		super.run_phase(phase);
		forever 
		begin
			drive();
		end
	endtask

	task drive();
		xtn=axi_master_xtn::type_id::create("xtn");     //not randomised and nor being started so how will it generate values for read_awaddr ?

		fork
			begin //AW
				sem_awaddr.get(1);
				read_awaddr(xtn);		//why not declare xtn locally in read_awaddr
				sem_awaddr.put(1);
				sem_awcd.put(1);
			end

			begin //W
				sem_awcd.get(1);
				sem_awdata.get(1);
				read_data(q1.pop_front());
				sem_awdata.put(1);
				sem_wdrp.put(1);
			end

			begin //B
				sem_wdrp.get(1);
				sem_wrp.get(1);
				drive_wresp(q2.pop_front());
				sem_wrp.put(1);
			end

			begin //AR
				sem_rac.get(1);
				slave_raddr();
				sem_rac.put(1);
				sem_radc.put(1);
			end
			begin //R
				sem_radc.get(1);
				sem_rdc.get(1);
				slave_rdata(q3.pop_front());
				sem_rdc.put(1);
			end

		join_any

	endtask

	task read_awaddr(axi_master_xtn xtn);
		$display("start of read_awaddr");
		repeat($urandom_range(1,5))
			@(svif.slave_drv_cb);

		svif.slave_drv_cb.awready <=1;

		@(svif.slave_drv_cb);
		wait(svif.slave_drv_cb.awvalid)      //why here ?

			xtn.aresetn=svif.slave_drv_cb.aresetn;
			xtn.awid=svif.slave_drv_cb.awid;
			xtn.awlen=svif.slave_drv_cb.awlen;
			xtn.awsize=svif.slave_drv_cb.awsize;
			xtn.awburst=svif.slave_drv_cb.awburst;
			xtn.awvalid=svif.slave_drv_cb.awvalid;
			xtn.awaddr=svif.slave_drv_cb.awaddr;

			q1.push_back(xtn);//W channel
			q2.push_back(xtn);//B channel
			svif.slave_drv_cb.awready <=0;
	
		repeat($urandom_range(1,5))
			@(svif.slave_drv_cb);
		
		$display("end of read_awaddr");		
	endtask

	task read_data(axi_master_xtn xtn);
		int mem[int];
		$display("start of read_data");
		xtn.cal_addr();
         	xtn.strb_cal();
		$displayh("aligned: %h",xtn.aligned_addr);
		$displayh("address calculated in slave side are %p",xtn.addr);
		
		for(int i=0;i<(xtn.awlen+1);i++)
		begin
			svif.slave_drv_cb.wready <=1;
			@(svif.slave_drv_cb);
			wait(svif.slave_drv_cb.wvalid)
			$display("slave driver start of awvalid");
			$display("wstrb in slave driver is:%p",svif.slave_drv_cb.wstrb);
	
			if(svif.slave_drv_cb.wstrb==15)
				mem[xtn.addr[i]]=svif.slave_drv_cb.wdata;
			if(svif.slave_drv_cb.wstrb==8)
				mem[xtn.addr[i]]=svif.slave_drv_cb.wdata[31:24];
			if(svif.slave_drv_cb.wstrb==4)
				mem[xtn.addr[i]]=svif.slave_drv_cb.wdata[23:16];
			if(svif.slave_drv_cb.wstrb==2)
				mem[xtn.addr[i]]=svif.slave_drv_cb.wdata[15:8];
			if(svif.slave_drv_cb.wstrb==1)
				mem[xtn.addr[i]]=svif.slave_drv_cb.wdata[7:0];
			if(svif.slave_drv_cb.wstrb==7)
				mem[xtn.addr[i]]=svif.slave_drv_cb.wdata[23:0];
			if(svif.slave_drv_cb.wstrb==14)
				mem[xtn.addr[i]]=svif.slave_drv_cb.wdata[31:8];
			if(svif.slave_drv_cb.wstrb==12)
				mem[xtn.addr[i]]=svif.slave_drv_cb.wdata[31:16];
			if(svif.slave_drv_cb.wstrb==3)
				mem[xtn.addr[i]]=svif.slave_drv_cb.wdata[15:0];	

			$display("value inside mem is:%p",mem[xtn.addr[i]]);
			svif.slave_drv_cb.wready <=0;

			repeat($urandom_range(1,5))
				@(svif.slave_drv_cb);
			count=1;
		end
		$displayh("memory is %p",mem);
		$display("end of read_data");		
	endtask

	task drive_wresp(axi_master_xtn xtn);
		$display("start of drive_wresp");
	//	repeat($urandom_range(1,5))
	//		@(svif.slave_drv_cb);

		svif.slave_drv_cb.bvalid <=1;
		svif.slave_drv_cb.bresp <=0;		//0 is basically okay signal
		svif.slave_drv_cb.bid <=xtn.awid;
		$display("bid sent is %d",xtn.awid);

		@(svif.slave_drv_cb);
		wait(svif.slave_drv_cb.bready)	
		svif.slave_drv_cb.bvalid <=0;
		svif.slave_drv_cb.bresp <='hx;


		repeat($urandom_range(1,5))
			@(svif.slave_drv_cb);
		
		$display("end of drive_wresp");		
	endtask

	task slave_raddr();
		$display("start of slave_raddr");
		xtn1=axi_master_xtn::type_id::create("xtn1");

		repeat($urandom_range(1,5))
			@(svif.slave_drv_cb);

		svif.slave_drv_cb.arready <=1;

		@(svif.slave_drv_cb);
		wait(svif.slave_drv_cb.arvalid)

			xtn1.aresetn=svif.slave_drv_cb.aresetn;
			xtn1.arid=svif.slave_drv_cb.arid;
			xtn1.arlen=svif.slave_drv_cb.arlen;
			xtn1.arsize=svif.slave_drv_cb.arsize;
			xtn1.arburst=svif.slave_drv_cb.arburst;
		//	xtn1.arvalid=svif.slave_drv_cb.arvalid;
		//	xtn1.awaddr=svif.slave_drv_cb.awaddr;
			svif.slave_drv_cb.arready <=0;

			q3.push_back(xtn1);
	
		repeat($urandom_range(1,5))
			@(svif.slave_drv_cb);
		
		$display("end of slave_raddr");		
	endtask

	task slave_rdata(axi_master_xtn xtn1);
		int length =xtn1.arlen;
		$display("start of slave_rdata");
		for(int i=0;i<(length+1);i++)
		begin
		//	repeat($urandom_range(1,5))
		//		@(svif.slave_drv_cb);
			svif.slave_drv_cb.rdata <=$urandom;		//why not xtn1.rdata ?
			svif.slave_drv_cb.rvalid <=1;
			svif.slave_drv_cb.rid <=xtn1.arid;
			svif.slave_drv_cb.rresp <=0;


			if(i==(length))
				svif.slave_drv_cb.rlast <=1;
			else
				svif.slave_drv_cb.rlast <=0;
	

			@(svif.slave_drv_cb);
			wait(svif.slave_drv_cb.rready)	
			svif.slave_drv_cb.rvalid <=0;
			svif.slave_drv_cb.rlast <=0;	
			svif.slave_drv_cb.rresp <='hz;			//why x or z


			repeat($urandom_range(1,5))
				@(svif.slave_drv_cb);
		end
		
		$display("end of drive_wresp");		
	endtask


endclass

