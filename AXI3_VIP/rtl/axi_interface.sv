interface axi_interface(input bit clk);
//write address
	bit aresetn;

	bit [3:0] awid;
	bit [31:0] awaddr;
	bit [7:0] awlen;
	bit [2:0] awsize;
	bit [1:0] awburst;
	logic awready;
	bit awvalid;

//write data
	bit [3:0] wid;
	bit [31:0] wdata;
	bit [3:0] wstrb;
	bit wlast;
	logic wready;
	bit wvalid;

//write response
	bit [3:0] bid;
	logic [1:0] bresp;
	bit bvalid;
	logic bready;

//read address
	bit [3:0] arid;
	bit [31:0] araddr;
	bit [7:0] arlen;
	bit [2:0] arsize;
	bit [1:0] arburst;
	logic arready;
	bit arvalid;

//read data
	bit [3:0] rid;
	bit [31:0] rdata;
	logic [1:0] rresp;
	bit rlast;
	logic rready;
	bit rvalid;


	clocking master_drv_cb @(posedge clk);
		default input #1 output #1;
		input awready,wready,bvalid,bid,bresp;
		input arready,rid,rdata,rresp,rlast,rvalid;
		output aresetn, awid,awaddr,awlen,awsize,awburst,awvalid,wid,wdata,wstrb,wlast,wvalid,bready;
		output arid,araddr,arlen,arsize,arburst,arvalid,rready;
	endclocking

	clocking master_mon_cb @(posedge clk);
		default input #1 output #1;
		input aresetn, awready,wready,bvalid,bid,bresp;
		input arready,rid,rdata,rresp,rlast,rvalid;
		input awid,awaddr,awlen,awsize,awburst,awvalid,wid,wdata,wstrb,wlast,wvalid,bready;
		input arid,araddr,arlen,arsize,arburst,arvalid,rready;
	endclocking

	clocking slave_drv_cb @(posedge clk);
		default input #1 output #1;
		output awready,wready,bvalid,bid,bresp;
		output arready,rid,rdata,rresp,rlast,rvalid;
		input aresetn, awid,awaddr,awlen,awsize,awburst,awvalid,wid,wdata,wstrb,wlast,wvalid,bready;
		input arid,araddr,arlen,arsize,arburst,arvalid,rready;
	endclocking

	clocking slave_mon_cb @(posedge clk);
		default input #1 output #1;
		input aresetn, awready,wready,bvalid,bid,bresp;
		input arready,rid,rdata,rresp,rlast,rvalid;
		input awid,awaddr,awlen,awsize,awburst,awvalid,wid,wdata,wstrb,wlast,wvalid,bready;
		input arid,araddr,arlen,arsize,arburst,arvalid,rready;
	endclocking

	modport MASTER_DRV (clocking master_drv_cb);
	modport MASTER_MON (clocking master_mon_cb);
	modport SLAVE_DRV (clocking slave_drv_cb);
	modport SLAVE_MON (clocking slave_mon_cb);
	
endinterface

