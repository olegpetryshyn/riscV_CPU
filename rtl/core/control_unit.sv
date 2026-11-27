// ===============================================================================================
// file name: control_unit ==> control unit
// function: receives instruction from the memory and outputs the control data necessary to 
// execute it. In this implementation the control unit does not receive the zero flag (it will
// be done in the top level part)
// ===============================================================================================

 
 module control_unit import isa_pkg::*;
 (
   input   opcode_e      opcode,           //type-identifier initialised by ISA package 
   input   logic   [2:0] funct3,          
   input   logic   [6:0] funct7,
   output  logic         alu_src_a,        // Selects first alu operand (0: rs1, 1: PC)
   output  logic         alu_sel,          // Selects second alu operand (register or immediate)
   output  logic   [1:0] result_src,       // writeback from memory to register (load). 
                                           // 0 means writeback from ALU to register (arithmetic)
                                           // 1 means writeback from memory to register (load)
                                           // 2 means writeback from PC+4 to register (jal, jalr)
   output  logic         reg_write,        // Enables writing on  registers
   output  logic         mem_write,        // Enables writing on  memory
   output  logic         branch,           // Signals a branch to the top level
   output  logic         jump,             // Signals an unconditional jump (jal)
   output  logic         jalr,             // Signals an indirect jump (jalr)
    
    
   output  opcode_alu_e  op_alu            // outputs the enum corresponding the ALU operation 
 );




      // i can't use always_ff becouse of the single cycle architectural constraints:
      // some control signals woul be set a cycle larer, wich is not acceptable in this 
      // tipe of implementation

   always_comb begin
      // before starting with the cases, it is better to reset all control values
      alu_src_a   =  '0;
      alu_sel     =  '0;  
      result_src  =  2'b00;
      reg_write   =  '0;
      mem_write   =  '0;
      branch      =  '0;
      jump        =  '0;
      jalr        =  '0;
      op_alu      =  ALU_ADD; 

   case (opcode)
      OPCODE_OP:  // R-type operation chosen
      begin
            alu_sel     =  '0;  
            reg_write   =  '1;
            case (funct3)   //using funct3 to distinguish same tipe operations
                  3'b000: op_alu = (funct7[5])? ALU_SUB: ALU_ADD; // funct seven distinguishes between sub and sum
                  3'b001: op_alu = ALU_SLL;
                  3'b010: op_alu = ALU_SLT;
                  3'b011: op_alu = ALU_SLT; // unsigned comparison
                  3'b100: op_alu = ALU_XOR;
                  3'b101: op_alu = (funct7[5])? ALU_SRA: ALU_SRL; // funct seven distinguishes between srl and sra
                  3'b110: op_alu = ALU_OR;
                  3'b111: op_alu = ALU_AND;
                  default: op_alu = ALU_ADD; // in all other cases 
            endcase
      end
      OPCODE_OP_IMM: // I-type arithmetic operations
      begin
            alu_sel     =  '1;   // second operand is an immediate
            reg_write   =  '1;
            case (funct3) 
                  3'b000: op_alu = ALU_ADD; 
                  3'b001: op_alu = ALU_SLL;
                  3'b010: op_alu = ALU_SLT;
                  3'b011: op_alu = ALU_SLT; // unsigned comparison
                  3'b100: op_alu = ALU_XOR;
                  3'b101: op_alu = (funct7[5])? ALU_SRA: ALU_SRL; // funct seven distinguishes between srl and sra   
                  3'b110: op_alu = ALU_OR;
                  3'b111: op_alu = ALU_AND;
                  default: op_alu = ALU_ADD;     
            endcase
      end
      OPCODE_LOAD: 
      begin
            alu_sel     =  '1;   // using immediate as an offset
            result_src  =  2'b01;  // writeback from memory to register
            reg_write   =  '1;
            op_alu      =  ALU_ADD;  // the only operation needed to load a parameter
      end
      OPCODE_STORE: 
      begin
            alu_sel     =  '1;  
            mem_write   =  '1;
            op_alu      =  ALU_ADD;
      end
      OPCODE_BRANCH: 
      begin
            alu_sel     =  '0;   //confronts rs1 and rs2
            branch      =  '1;   
            op_alu      =  ALU_SUB; // to confront if equal
      end
      OPCODE_LUI:
      begin
            alu_sel     =  '1;
            reg_write   =  '1;
            op_alu      =  ALU_LUI;
      end
      OPCODE_AUIPC:
      begin
            alu_src_a   =  '1;   // first operand is PC
            alu_sel     =  '1;
            reg_write   =  '1;
            op_alu      =  ALU_AUIPC;
      end
      OPCODE_JAL:
      begin
            alu_src_a   =  '1;   // target = PC + imm
            alu_sel     =  '1;  
            reg_write   =  '1;
            jump        =  '1;
            op_alu      =  ALU_ADD;
            result_src  =  2'b10; // writeback from PC+4 to register (jal, jalr)
      end
      OPCODE_JALR:
      begin
            alu_sel     =  '1;  
            reg_write   =  '1;
            jalr        =  '1;
            op_alu      =  ALU_ADD;
            result_src  =  2'b10; // writeback from PC+4 to register (jal, jalr)
      end   
      OPCODE_SYSTEM:
      begin
            alu_sel     =  '1;  
            reg_write   =  '0;
      end
      OPCODE_FENCE:
      begin
            alu_sel     =  '1;  
            reg_write   =  '0;
      end
      OPCODE_AMO:
      begin
            alu_sel     =  '1;  
            reg_write   =  '0;
      end   
      default: 
      begin
            alu_src_a   =  1'b0;
            alu_sel     =  1'b0;
            result_src  =  2'b00;
            reg_write   =  1'b0;
            mem_write   =  1'b0;
            branch      =  1'b0;
            jump        =  1'b0;
            jalr        =  1'b0;
            op_alu      =  ALU_ADD;
      end


   endcase
   
   end

 endmodule

