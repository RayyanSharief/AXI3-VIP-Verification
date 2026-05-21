class axi_sb extends uvm_scoreboard;
`uvm_component_utils(axi_sb)

	uvm_tlm_analysis_fifo #(axi_master_xtn) mfifoh[];
	uvm_tlm_analysis_fifo #(axi_master_xtn) sfifoh[];

	axi_master_xtn sent;
	axi_master_xtn received;
	axi_master_xtn cov_sent;
	axi_master_xtn cov_received;
	axi_env_cfg env_cfgh;
	static int pkt_rcvd,pkt_cmprd;

	function void build_phase(uvm_phase phase);
		if(!uvm_config_db #(axi_env_cfg)::get(this,"","axi_env_cfg",env_cfgh))
			`uvm_fatal(get_type_name(),"env config object getting failed in scoreboard");
		if(env_cfgh.has_sb==1)
		begin
			mfifoh=new[env_cfgh.no_of_masters];
			foreach(mfifoh[i])
				mfifoh[i]=new($sformatf("mfifoh[%0d]",i),this);
			sfifoh=new[env_cfgh.no_of_slaves];
			foreach(sfifoh[i])
				sfifoh[i]=new($sformatf("sfifoh[%0d]",i),this);
//			sent=axi_master_xtn::type_id::create("sent");
//			received=axi_master_xtn::type_id::create("received");
		end
	endfunction

	covergroup master_cov;
		option.per_instance=1;
		awaddr_cp: coverpoint cov_sent.awaddr{bins awaddr_bin={[0:32'hffff_ffff]};}
		awburst_cp: coverpoint cov_sent.awburst{bins awburst_bin[]={[0:2]};}
		awsize_cp: coverpoint cov_sent.awsize{bins awsize_bin[]={[0:2]};}
		awlen_cp: coverpoint cov_sent.awlen{bins awlen_bin={[0:15]};}
		bresp_cp: coverpoint cov_sent.bresp{bins bresp_bin={0};}
		WRITE_ADDR: cross awburst_cp,awsize_cp,awlen_cp;
	endgroup

	covergroup master_cov1 with function sample(int i);
		option.per_instance=1;
		wdata_cp: coverpoint cov_sent.wdata[i]{bins wdata_bin={[0:32'hffff_ffff]};}
		wstrb_cp: coverpoint cov_sent.wstrb[i]{bins wstrobe_bin0={4'b1111};
						       bins wstrobe_bin1={4'b1100};
						       bins wstrobe_bin2={4'b0011};
						       bins wstrobe_bin3={4'b1000};
						       bins wstrobe_bin4={4'b0100};
						       bins wstrobe_bin5={4'b0010};
						       bins wstrobe_bin6={4'b0001};
						       bins wstrobe_bin7={4'b1110};}

		WRITE_ADDR: cross wdata_cp,wstrb_cp;
	endgroup

	covergroup slave_cov;
		option.per_instance=1;
		araddr_cp: coverpoint cov_received.araddr{bins araddr_bin={[0:32'hffff_ffff]};}
		arburst_cp: coverpoint cov_received.arburst{bins arburst_bin[]={[0:2]};}
		arsize_cp: coverpoint cov_received.arsize{bins arsize_bin[]={[0:2]};}
		arlen_cp: coverpoint cov_received.arlen{bins arlen_bin={[0:15]};}
		READ_ADDR: cross arburst_cp,arsize_cp,arlen_cp;
	endgroup

	covergroup slave_cov1 with function sample(int i);
		option.per_instance=1;
		rdata_cp: coverpoint cov_received.rdata[i]{bins rdata_bin={[0:32'hffff_ffff]};}
		rresp_cp: coverpoint cov_received.rresp[i]{bins rresp_bin={0};}
//		WRITE_ADDR: cross wdata_cp,wstrb_cp;
	endgroup


	function new(string name = "axi_sb",uvm_component parent);
		super.new(name, parent);
		master_cov=new();
		master_cov1=new();
		slave_cov=new();
		slave_cov1=new();
	endfunction


	task run_phase(uvm_phase phase);
		forever
		begin
			mfifoh[0].get(sent);
			sfifoh[0].get(received);
			pkt_rcvd++;

		//	if(!sent.compare(received))
		//		`uvm_error("SCOREBOARD","Master and Slave packet mismatch");

			if(sent.compare(received))
			begin
				cov_sent=sent;
				cov_received=sent;
				pkt_cmprd++;
				master_cov.sample();
				slave_cov.sample();
				if(sent.wvalid)
				begin
					foreach(sent.wdata[i])
					begin
						master_cov1.sample(i);	
					end
				end
				if(sent.rvalid)
				begin
					foreach(sent.rdata[i])
					begin
						slave_cov1.sample(i);	
					end
				end					
			end
			
			else
				`uvm_error("SCOREBOARD","Master and Slave packet mismatch");
		end
	endtask

	function void report_phase(uvm_phase phase);
		`uvm_info("SCOREBOARD",$sformatf("No of packets received: %0d",pkt_rcvd),UVM_LOW)
		`uvm_info("SCOREBOARD",$sformatf("No of packets compared: %0d",pkt_cmprd),UVM_LOW)				
	endfunction

endclass

