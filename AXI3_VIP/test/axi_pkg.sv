package axi_pkg;
	import uvm_pkg::*;
	`include "uvm_macros.svh"
	
	`include "axi_master_cfg.sv"
	`include "axi_slave_cfg.sv"
	`include "axi_env_cfg.sv"


	`include "axi_master_xtn.sv"
	`include "axi_master_seqr.sv"
	`include "axi_master_mon.sv"
	`include "axi_master_drv.sv"
	`include "axi_master_agent.sv"
	`include "axi_master_seq.sv"
	`include "axi_master_agent_top.sv"

	`include "axi_slave_xtn.sv"
	`include "axi_slave_seqr.sv"
	`include "axi_slave_mon.sv"
	`include "axi_slave_drv.sv"
	`include "axi_slave_agent.sv"
	`include "axi_slave_seq.sv"
	`include "axi_slave_agent_top.sv"

	`include "axi_sb.sv"

	`include "axi_env.sv"
	`include "axi_test.sv"

	
endpackage

