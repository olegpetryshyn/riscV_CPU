//==========================================================================================
// name: ALU_32bit
// function: describes the ALU operations that will be used in the CPU
//==========================================================================================



   // importing isa pakage
   // using XLEN to define the lenght of the imputs & output
module ALU_32bit import isa_pkg::*;  
   ( 
      input    logic    [XLEN-1:0]  a,
      input    logic    [XLEN-1:0]  b,  
      input    opcode_alu_e  ALU_op,       // using the opcode ALU defined in the ISA
      output   logic    [XLEN-1:0]  out,
      output   logic                zero

   );



   // selecting the opreations
   // all shifts are done using the lower 5 bits (2^5 = 32)
   // each operation may be selected depending on the operation type (R,I ecc...)
   // the selection will happen in the control unit

 always_comb begin
    case (ALU_op) 
         ALU_ADD: out = a+b;
         ALU_SUB: out = a-b;
         ALU_AND: out = a&b;
         ALU_OR:  out = a|b;
         ALU_XOR: out = a^b;
         ALU_SLT: out = ($signed(a)< $signed(b) ) ? 32'd1: 32'd0; // signed comparison
         ALU_LUI: out = b;                            // b already shifted by 12 bits by immediate generator
         ALU_AUIPC: out = a + b;                      // b already shifted by 12 bits by immediate generator
         ALU_SLL: out = a << b[4:0];                  // logical left shift
         ALU_SRL: out = a >> b[4:0];                  // logical right shift
         ALU_SRA: out = $signed(a) >>> b[4:0];        // arithmetic right shift. preserves the sign bit of a when shifting right.
         ALU_NOP: out = 32'b0;                        // no operation   
         ALU_SLTU: out = ($unsigned(a) < $unsigned(b)) ? 32'd1: 32'd0; // unsigned comparison
         default: out = 32'b0;  
    endcase
 end
   
   // zero flag assignment (for branching)
   assign zero = (out == 32'b0) ? 1'b1:1'b0;

endmodule


