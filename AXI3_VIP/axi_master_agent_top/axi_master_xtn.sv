class axi_master_xtn extends uvm_sequence_item;
`uvm_object_utils(axi_master_xtn)
	bit aresetn;
//write address
	rand bit [3:0] awid;
	rand bit [31:0] awaddr;
	rand bit [7:0] awlen; //8 bits here but 4 bits in interface ?
	rand bit [2:0] awsize;
	rand bit [1:0] awburst;
	logic awready;
	bit awvalid;

//write data
	rand bit [3:0] wid;
	rand bit [31:0] wdata [];
	bit [3:0] wstrb[];
	bit wlast;
	logic wready;
	bit wvalid;

//write response
	rand bit [3:0] bid;
	logic [1:0] bresp;
	bit bvalid;
	logic bready;

//read address
	rand bit [3:0] arid;
	rand bit [31:0] araddr;
	rand bit [7:0] arlen;
	rand bit [2:0] arsize;
	rand bit [1:0] arburst;
	logic arready;
	bit arvalid;

//read data
	rand bit [3:0] rid;
	rand bit [31:0] rdata [];
	logic [1:0] rresp[];
	bit rlast;
	logic rready;
	bit rvalid;
///////////////////////////////////////////
        bit [31:0]addr[];
        int no_bytes;
        int aligned_addr;
        int start_addr;
/////////////read////////////////////////
//        bit [3:0] rstrb[];
        bit [31:0]raddr[];
        int no_rbytes;
        int aligned_raddr;
        int start_raddr;


	
	constraint WD{wdata.size()==(awlen+1);}
	constraint RD{rdata.size()==(arlen+1);}

	constraint AWB{awburst dist{0:=10,1:=10,2:=10};}
	constraint ARB{arburst dist{0:=10,1:=10,2:=10};}

	constraint AWSS{awsize inside{0,1,2};}
	constraint ARSS{arsize inside{0,1,2};}

	constraint AWS{awsize dist{0:=10,1:=10,2:=10};}
	constraint ARS{arsize dist{0:=10,1:=10,2:=10};}

	constraint WRID{wid==awid;}
	constraint BID{bid==wid;}	
	constraint RDID{rid==arid;}

	constraint WDAT{if(awburst==2)(awlen+1) inside{2,4,8,16};} //why only for wrapped burst? ans:coz it uses cache memory
	constraint RDAT{if(arburst==2)(arlen+1) inside{2,4,8,16};}

	constraint write_allign_c1{((awburst==2'b10||awburst==2'b00)&& awsize==1) -> awaddr%2==0;} //alignment for wrap & fixed
	constraint write_allign_c2{((awburst==2'b10||awburst==2'b00)&& awsize==2) -> awaddr%4==0;}

	constraint read_allign_c1{((arburst==2'b10||arburst==2'b00)&& arsize==1) -> araddr%2==0;} //alignment for wrap & fixed
	constraint read_allign_c2{((arburst==2'b10||arburst==2'b00)&& arsize==2) -> araddr%4==0;}

	//constraint max_boundary_wr{(2**awsize)*(awlen+1)<4096;}     //why this constraint   
	//constraint max_boundary_rd{(2**arsize)*(arlen+1)<4096;}

	constraint awlent{awlen inside {[0:15]};}
        constraint arlent{arlen inside {[0:15]};}

	function new(string name = "axi_master_xtn");
		super.new(name);
	endfunction
	
	
        function void post_randomize();
           no_bytes=2**awsize;
           aligned_addr= (int'(awaddr/no_bytes))*no_bytes;
           start_addr=awaddr;
           wstrb=new[awlen+1];

           /*********for read*************/
           no_rbytes=2**arsize;
           aligned_raddr= (int'(araddr/no_rbytes))*no_rbytes;
           start_raddr=araddr;
//           rstrb=new[arlen+1];
           /**********************/
           cal_addr();
           strb_cal();                                                                                      
           cal_raddr();
        endfunction

	function void cal_addr();
            bit wb;                                                                          //what is wb for ?
            int burst_len=awlen+1;
                int N=burst_len;
                int wrap_boundary=(int'(awaddr/(no_bytes*burst_len)))*(no_bytes*burst_len); //formula acc to axi specs
                int addr_n=wrap_boundary+(no_bytes*burst_len);
                addr=new[awlen+1];
                addr[0]=awaddr;

               /*********************/
                no_bytes=2**awsize;
                aligned_addr= (int'(awaddr/no_bytes))*no_bytes;
                start_addr=awaddr;
              /*********************/

                for(int i=2;i<(burst_len+1);i++)
                   begin
                      if(awburst==0)
                           addr[i-1]=awaddr;

                      if(awburst==1)
                           begin
                               addr[i-1]=aligned_addr+(i-1)*no_bytes;
                           end

                      if(awburst==2)
                           begin
                               if(wb==0)
                                   begin
                                       addr[i-1]=aligned_addr+(i-1)*no_bytes;
                                       if(addr[i-1]==(wrap_boundary+(no_bytes*burst_len))) //why not write addr_n here ?
                                       begin
                                           addr[i-1]=wrap_boundary;
                                           wb++;
                                       end
                                   end

                               else
                                   addr[i-1]=start_addr+((i-1)*no_bytes)-(no_bytes*burst_len);
                           end
                  end
        endfunction

	function void strb_cal();
        int data_bus_bytes=4;
        int lower_byte_lane,upper_byte_lane;


        int lower_byte_lane_0=start_addr-((int'(start_addr/data_bus_bytes))*data_bus_bytes);
        int upper_byte_lane_0=(aligned_addr+(no_bytes-1))-((int'(start_addr/data_bus_bytes))*data_bus_bytes);


        for(int j=lower_byte_lane_0;j<=upper_byte_lane_0;j++)
        begin
                wstrb[0][j]=1;
        end


        for(int i=1;i<(awlen+1);i++)
                begin
                                lower_byte_lane=addr[i]-(int'(addr[i]/data_bus_bytes))*data_bus_bytes;
                                        upper_byte_lane=lower_byte_lane+no_bytes-1;
                                        for(int j=lower_byte_lane;j<=upper_byte_lane;j++)
                                                wstrb[i][j]=1;
            end
        endfunction
	
	function void cal_raddr();
            bit wb;
            int burst_len=arlen+1;
                int N=burst_len;
                int wrap_boundary=(int'(araddr/(no_rbytes*burst_len)))*(no_rbytes*burst_len);
                int raddr_n=wrap_boundary+(no_rbytes*burst_len);
                raddr=new[arlen+1];
                raddr[0]=araddr;

               /*********************/
                no_rbytes=2**arsize;
                aligned_raddr= (int'(araddr/no_rbytes))*no_rbytes;
                start_raddr=araddr;
              /*********************/

                for(int i=2;i<(burst_len+1);i++)
                   begin
                      if(arburst==0)
                           raddr[i-1]=araddr;

                      if(arburst==1)
                           begin
                               raddr[i-1]=aligned_raddr+(i-1)*no_rbytes;
                           end

                      if(arburst==2)
                           begin
                               if(wb==0)
                                   begin
                                       raddr[i-1]=aligned_raddr+(i-1)*no_rbytes;
                                       if(raddr[i-1]==(wrap_boundary+(no_rbytes*burst_len)))
                                       begin
                                           raddr[i-1]=wrap_boundary;
                                           wb++;
                                       end
                                   end

                               else
                                   raddr[i-1]=start_raddr+((i-1)*no_rbytes)-(no_rbytes*burst_len);
                           end
                  end
        endfunction





         function void  do_print (uvm_printer printer);
                super.do_print(printer);

                //write address channel
                //                   starting name          bitstream value     size       radix for printing
                printer.print_field( "awid",                this.awid,         4,          UVM_DEC);
                printer.print_field( "awaddr",              this.awaddr,       32,          UVM_HEX);
                printer.print_field( "awlen",               this.awlen,        4,          UVM_DEC);
                printer.print_field( "awsize",              this.awsize,       3,          UVM_DEC);
                printer.print_field( "awburst",             this.awburst,      2,          UVM_DEC);

                //write data channel
                //                   starting name          bitstream value     size             radix for printing
                printer.print_field( "wid",                this.wid,         4,           UVM_DEC);
                foreach(this.wdata[i])
                    begin
                printer.print_field( "wdata",              this.wdata[i],    32 ,  UVM_HEX);
                printer.print_field( "wstrb",              this.wstrb[i],     4,            UVM_BIN);
                printer.print_field( "wlast",              this.wlast,        1,            UVM_DEC);
                    end

                //Write Response Channel
                //                   starting name          bitstream value     size             radix for printing
                printer.print_field( "bid",                this.bid,           4,           UVM_DEC);
                printer.print_field( "bresp",              this.bresp,         2,           UVM_DEC);


                //read address channel
                //                   starting name          bitstream value     size       radix for printing
                printer.print_field( "arid",                this.arid,         4,          UVM_DEC);
                printer.print_field( "araddr",              this.araddr,       32,          UVM_HEX);
                printer.print_field( "arlen",               this.arlen,        8,          UVM_DEC);
                printer.print_field( "arsize",              this.arsize,       3,          UVM_DEC);
                printer.print_field( "arburst",             this.arburst,      2,          UVM_DEC);

                //read data channel
                //                   starting name          bitstream value     size             radix for printing
                printer.print_field( "rid",                this.rid,           4,           UVM_DEC);
                foreach(this.rdata[i])
                    begin
                printer.print_field( "rdata",              this.rdata[i],     32,     UVM_HEX);
                printer.print_field( "rresp",              this.rresp[i],       2,            UVM_DEC);
                    end

         endfunction:do_print





	function bit do_compare (uvm_object rhs,uvm_comparer comparer);
   		axi_master_xtn rhs_;
    		if(!$cast(rhs_,rhs))
            	    begin
            	     `uvm_fatal("do_compare","failed")
               	      return 0;
             	    end
       	  	// `uvm_info("AXI XTN",$sformatf("printing rhs_ xtn from axi_xtn\n %s", rhs_.sprint()),UVM_LOW)
         	// `uvm_info("AXI XTN",$sformatf("printing this xtn from axi_xtn\n %s", this.sprint()),UVM_LOW)
	          
       	  	return 
		super.do_compare(rhs,comparer) &&
       	 	this.awid==rhs_.awid  &&
        	this.awaddr==rhs_.awaddr &&
        	this.awlen==rhs_.awlen &&
        	this.awsize==rhs_.awsize &&
        	this.awburst==rhs_.awburst &&

        	this.wid==rhs_.wid &&
        	//foreach(wdata[i])
       		// begin
        	this.wdata==rhs_.wdata &&
        	this.wstrb==rhs_.wstrb &&
		//end

        	//Declaration of Write Response Channel Signals
        	this.bid==rhs_.bid &&
      		this.bresp===rhs_.bresp &&

        	this.arid==rhs_.arid  &&
        	this.araddr==rhs_.araddr &&
        	this.arlen==rhs_.arlen &&
        	this.arsize==rhs_.arsize &&
        	this.arburst==rhs_.arburst &&

        	this.rid==rhs_.rid &&
        	//foreach(rdata[i])
       		// begin
        	this.rresp===rhs_.rresp &&
        	this.rdata==rhs_.rdata;
		//end

	endfunction

endclass

