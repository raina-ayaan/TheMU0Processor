// COMP12111 Exercise 3 - MU0_Alu 
// Version 2024. P W Nutter
//
// MU0 ALU design 
//
// Comments:
//Implemented the ALU for MU0
//Done by Ayaan on Nov 21
//

// Do not touch the following line it is required for simulation 
`timescale 1ns/100ps 

// module header

module MU0_Alu (
               input  logic  [15:0]  X, 
               input  logic  [15:0]  Y, 
               input  logic  [1:0]   M, 
               output logic  [15:0]  Q
	       );


// behavioural description for the ALU


always_comb begin
	case(M)
		2'b00:Q=Y;            //If M=00 then Q=Y (passthrough)
		2'b01:Q=X+Y;          //If M=01 then Q=X+Y (ADD)
		2'b10:Q=X+1;          //If M=10 then Q=X+1 (for incrementing the PC)
		2'b11:Q=X-Y;          //iF M=11 then Q=X-Y (SUB)
	endcase
end




endmodule 
 
