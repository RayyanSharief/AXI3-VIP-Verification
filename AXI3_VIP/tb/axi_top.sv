module axi_top;
	import uvm_pkg::*;
	import axi_pkg::*;
	`include "uvm_macros.svh"
	bit clk;

	always
		#5 clk= ~clk;

	axi_interface axi_if(clk);

	initial
	begin
		uvm_config_db #(virtual axi_interface)::set(null,"*","axi_iff",axi_if);
		run_test();
	end
	
	property ar;
		@(posedge clk)	$fell(axi_if.arvalid) |-> $fell(axi_if.arready);
	endproperty: ar

	property rv;
		@(posedge clk)	$fell(axi_if.rvalid) |-> $fell(axi_if.rready);
	endproperty: rv

	property aw;
		@(posedge clk)	$fell(axi_if.awvalid) |-> $fell(axi_if.awready);
	endproperty: aw

	property wv;
		@(posedge clk)	$fell(axi_if.wvalid) |-> $fell(axi_if.wready);
	endproperty: wv

	property bv;
		@(posedge clk)	$fell(axi_if.bvalid) |-> $fell(axi_if.bready);
	endproperty: bv

	property aw_s;
		@(posedge clk)	axi_if.awvalid && ~axi_if.awready |=> ($stable(axi_if.awaddr) && $stable(axi_if.awlen) && $stable(axi_if.awsize) && $stable(axi_if.awburst) && $stable(axi_if.awvalid) && $stable(axi_if.awid)) until axi_if.awready[->1] ;
	endproperty: aw_s

	property ar_s;
		@(posedge clk)	axi_if.arvalid && ~axi_if.arready |=> ($stable(axi_if.araddr) && $stable(axi_if.arlen) && $stable(axi_if.arsize) && $stable(axi_if.arburst) && $stable(axi_if.arvalid) && $stable(axi_if.arid)) until axi_if.arready[->1] ;
	endproperty: ar_s

	property rv_s;
		@(posedge clk)	axi_if.rvalid && ~axi_if.rready |=> ($stable(axi_if.rdata) && $stable(axi_if.rresp) && $stable(axi_if.rlast) && $stable(axi_if.rvalid) && $stable(axi_if.rid)) until axi_if.rready[->1] ;
	endproperty: rv_s

	property wv_s;
		@(posedge clk)	axi_if.wvalid && ~axi_if.wready |=> ($stable(axi_if.wdata) && $stable(axi_if.wlast) && $stable(axi_if.wstrb) && $stable(axi_if.wlast) && $stable(axi_if.wvalid) && $stable(axi_if.wid)) until axi_if.wready[->1] ;	
	endproperty: wv_s

	property bv_s;
		@(posedge clk)	axi_if.bvalid && ~axi_if.bready |=> ($stable(axi_if.bresp) && $stable(axi_if.bid)) until axi_if.bready[->1] ;	
	endproperty: bv_s





	AR: assert property(ar);
	RV: assert property(rv);
	AW: assert property(aw);
	WV: assert property(wv);
	BV: assert property(bv);

	AR_S: assert property(ar_s);
	RV_S: assert property(rv_s);
	AW_S: assert property(aw_s);
	WV_S: assert property(wv_s);
	BV_S: assert property(bv_s);


	COV_AR: cover property(ar);
	COV_RV: cover property(rv);
	COV_AW: cover property(aw);
	COV_WV: cover property(wv);
	COV_BV: cover property(bv);

	COV_AR_S: cover property(ar_s);
	COV_RV_S: cover property(rv_s);
	COV_AW_S: cover property(aw_s);
	COV_WV_S: cover property(wv_s);
	COV_BV_S: cover property(bv_s);


endmodule

