// COMP12111 Exercise 3 - MU0_Mux12 Testbench
// Version 2024. P W Nutter
//
// Testbench for the 2-to-1 12-bit MUX
// DUT is instantiated for you.
// Need to complete the test stimulus.
//
// Comments:
//Added the stimulus for the 12 bit multiplexer
//Done by Ayaan on Nov 21
//

// Do not touch the following lines as they required for simulation 
`timescale  1ns / 100ps 

module MU0_Mux12_Testbench();

//  Internal signals have been defined for you
//  and must be used for this excercise 
//  DO NOT alter the names of these signals 

logic   [11:0] A, B;
logic          S; 
logic   [11:0] Q; 


// The design has been instantiated for you below:

MU0_Mux12 top(.A(A), .B(B), .S(S), .Q(Q) );


/* Comment block

#VALUE      creates a delay of VALUE ps
a=VALUE;    sets the value of input 'a' to VALUE
$stop;      tells the simulator to stop

*/

initial
begin
// Enter you stimulus below this line
// -------------------------------------------------------
	S=1'bx;
	A=12'bxxxxxxxxxxxx;
	B=12'bxxxxxxxxxxxx;
	//Q	should be unknown
	#100;
	
	S=1'b0;
	A=12'b000000001111;
	B=12'b000011110101;
	//Q should be F
	
	#100;
	S=1'b1;
	A=12'b110011100111;
	B=12'b000000001001;
	//Q should be 9
	#100;
	




// -------------------------------------------------------
// Please make sure your stimulus is above this line

#100 $stop;
end


endmodule
 
