// COMP12111 Exercise 3 - MU0_Reg16 Testbench
// Version 2024. P W Nutter
//
// Testbench for the 16-bit Register
// DUT is instantiated for you.
// Need to complete the test stimulus.
//
// Comments:
//Added test cases for the 16 bit register
//Done by Ayaan on Nov 21
//

// Do not touch the following lines as they required for simulation 
`timescale  1ns / 100ps 

module MU0_Reg16_Testbench();

//  Internal signals have been defined for you
//  and must be used for this excercise 
//  DO NOT alter the names of these signals 

logic   [15:0] D;
logic          Clk;
logic          Reset;
logic          En; 
logic   [15:0] Q;


// The design has been instantiated for you below:

MU0_Reg16 top(.D(D), .Clk(Clk), .Reset(Reset), .En(En), .Q(Q) );


/* Comment block

#VALUE      creates a delay of VALUE ps
a=VALUE;    sets the value of input 'a' to VALUE
$stop;      tells the simulator to stop

*/

// Clk setup
initial Clk = 0;
always // always do the following
begin
#50 // wait half a clock period
Clk = ~Clk; // invert the clock
end

initial
begin
// Enter you stimulus below this line
// -------------------------------------------------------

	#100
	Reset=0;
	En=1;
	D=16'b0000000000001111;
	//Q should become F
	#100
	En=0;
	D=16'b1111111111111111;
	//Q should remain F
	#100
	Reset=1;
	En=1;
	D=16'b0000111100001111;
	//Q should reset to 0





// -------------------------------------------------------
// Please make sure your stimulus is above this line

#100 $stop;
end


endmodule
 
