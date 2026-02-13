// COMP12111 Exercise 3 - MU0_Mux12 
// Version 2024. P W Nutter
// 
// 2-to-1 12-bit MUX implementation
//
// Implement using behavioural Verilog
//
// Comments:
//Added implementation for the 12 bit multiplexer
//Done by Ayaan on Nov 21
//

// Do not touch the following line it is required for simulation 
`timescale 1ns/100ps
 

// module definition

module MU0_Mux12 (
input  logic [11:0] A, 
input  logic [11:0] B, 
input  logic        S, 
output logic [11:0] Q);


// Combinatorial logic for 2to1 multiplexor
// S is select, A channel0, B channel1

always_comb begin
	case(S)
		1'b0:Q=A;              //if S=0 then Q=A
		1'b1:Q=B;              //if S=1 then Q=B
	endcase
end

 


endmodule 
 
