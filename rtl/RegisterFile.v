`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: Academic Project
// Engineer: Original code by Soheil Naderi, Debugged & Refactored by Amin Maki
// 
// Create Date: Fall 2026
// Design Name: 32-bit Single-Cycle MIPS Processor
// Module Name: RegisterFile
// Project Name: MIPS_SingleCycle
// Target Devices: ???
// Tool Versions: ???
// Description: 
// 32x32-bit dual-port asynchronous read, single-port synchronous write register 
// file for the MIPS single-cycle datapath.
// 
// Modifications by Amin Maki:
// - Fixed critical 'Multiple Driver' synthesis error caused by splitting reset 
//   (posedge clk) and write (negedge clk) across two separate always blocks.
// - Fixed incomplete sensitivity list on read ports (always @(Aa or Ab)) by 
//   converting read paths to pure continuous combinational assignments.
// - Added parameterized support for standard MIPS hardwired $zero register vs. 
//   legacy testbench preload values (R[0]=2, R[1]=3).
// - Upgraded to ANSI Verilog-2001 port declarations.
// 
// Dependencies: None
// 
// Revision:
// Revision 0.01 - File Created
// Revision 1.00 - Fixed multi-driver bug and synthesis issues
// Additional Comments:
// Corresponds to GitHub Project Task: MIPS #1 (Reg file).
// 
//////////////////////////////////////////////////////////////////////////////////
module RegisterFile #(
    parameter DATA_WIDTH      = 32,
    parameter REG_AMOUNT      = 32,
    parameter ADDR_WIDTH      = $clog2(REG_AMOUNT)
    // ,parameter USE_LEGACY_INIT = 1  // 1: R[0]=2, R[1]=3 for legacy test | 0: Standard MIPS ($0 hardwired to 0)
)(

    input  wire                  clk,
    input  wire                  rst,
    input  wire                  reg_write,   	// RW
    input  wire [ADDR_WIDTH-1:0] read_addr_1, 	// Aa (rs)
    input  wire [ADDR_WIDTH-1:0] read_addr_2, 	// Ab (rt)
    input  wire [ADDR_WIDTH-1:0] write_addr, 	// Ad (rd/rt)
    input  wire [DATA_WIDTH-1:0] write_data, 	// D
    output wire [DATA_WIDTH-1:0] read_data_1, 	// A
    output wire [DATA_WIDTH-1:0] read_data_2  	// B
);
    
    reg [DATA_WIDTH-1:0] registers [0:REG_AMOUNT-1];

    // Asynchronous (Combinational) Dual-Port Read
    assign read_data_1 = (read_addr_1 == {ADDR_WIDTH{1'b0}})    ? {DATA_WIDTH{1'b0}} :
                     (reg_write && (read_addr_1 == write_addr)) ? write_data         : registers[read_addr_1];

    assign read_data_2 = (read_addr_2 == {ADDR_WIDTH{1'b0}})    ? {DATA_WIDTH{1'b0}} :
                     (reg_write && (read_addr_2 == write_addr)) ? write_data         : registers[read_addr_2];

    /* // for legacy test
    assign read_data_1 = (!USE_LEGACY_INIT && (read_addr_1 == {ADDR_WIDTH{1'b0}})) ? {DATA_WIDTH{1'b0}} : registers[read_addr_1];
    assign read_data_2 = (!USE_LEGACY_INIT && (read_addr_2 == {ADDR_WIDTH{1'b0}})) ? {DATA_WIDTH{1'b0}} : registers[read_addr_2];
    */
    
    integer i;
    
    // Synchronous Reset and Write (Single clock edge to prevent Multiple Drivers)
    always @(posedge clk) begin
        if (rst) begin
            for (i = 0; i < REG_AMOUNT; i = i + 1) begin
                registers[i] <= {DATA_WIDTH{1'b0}};
            end
	    /*
            if (USE_LEGACY_INIT) begin
                registers[0] <= 32'd2;
                registers[1] <= 32'd3;
            end
            */
        end else if (reg_write) begin
            // In standard MIPS mode, prevent overwriting $zero (register 0)
            if (/*USE_LEGACY_INIT ||*/(write_addr != {ADDR_WIDTH{1'b0}})) begin
                registers[write_addr] <= write_data;
            end
        end
    end
 
endmodule
