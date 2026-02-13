// COMP12111 Exercise 3 - MU0_Reg16 
// Version 2024. P W Nutter
// 
// 16-bit Register implementation
//
// Implement using behavioural Verilog
//
// Comments:
//Added implementation for the 16 bit register
//Done by Ayaan on Nov 21
//

// Do not touch the following line it is required for simulation 
`timescale 1ns/100ps
 

// module definition

module MU0_Reg16 (
input  logic         Clk, 
input  logic         Reset,     
input  logic         En, 
input  logic  [15:0] D, 
output logic  [15:0] Q
 );

// behavioural code - clock driven

always_ff @(posedge Clk or posedge Reset) begin
	if(Reset)
		Q<=16'b0000000000000000;               //sets register to 0
	else if(En)                                //if En is high, then write the register
		Q<=D;
	else
		Q<=Q;
end







endmodule  
