//==========================================================================================
// name: rtv321_core
// function: connects all datapath modules together, receiving the inputs necessary 
// from the control unit. It contains internal wires to connect each module.  
//==========================================================================================

 module rv32I_core   import isa_pkg::*; 
(
    input  logic            clk,            //  external clk
    input  logic            rset_n,          //  reset
    output logic [XLEN-1:0] pc,             //  program counter
    input  logic [XLEN-1:0] inst,           //  full instruction
    input  logic [XLEN-1:0] dmem_rdata,  
    output logic [XLEN-1:0] dmem_addr,      //  write address in memory
    output logic [XLEN-1:0] dmem_wdata,     //  write data in memory
    output logic            dmem_we,        //  write enable 
    output logic [2:0]      dmem_funct3     //  to distinguish operation type 
                                            //  used in data memory
 );

//-----------------------------------------------------------------------------
// internal wires 
//------------------------------------------------------------------------------  
  
    // program counter
    logic [XLEN-1:0] pc_next;
    logic [XLEN-1:0] pc_4;
    logic [XLEN-1:0] pc_target;
    logic jump;
    logic jalr;
    logic branch_taken;     // when branch happens
    // immediate generator
    logic [XLEN-1:0]    imm_exit;

    // selectors 
    logic               alu_sel;            //second alu operand selector

    // control unit
    logic [1:0]   result_src;       // writeback from memory to register (load). 
                                        // 0 ==> from ALU to register (arithmetic)
                                        // 1 ==> from memory to register (load)
                                        // 2 ==> from PC+4 to register (jal, jalr) 
    logic         reg_write;        // Enables writing on  registers       
    logic         branch;           // Signals a branch to the top level
    opcode_alu_e  op_alu;           // outputs the enum corresponding the ALU operation 
          

    // registers
    logic [XLEN-1:0] register_wdata;
    logic [XLEN-1:0] rs1_data;
    logic [XLEN-1:0] rs2_data;

    // ALU
    logic [XLEN-1:0]    alu_result;
    logic               zero_flag;
    logic [XLEN-1:0]    alu_src_b;  // the second operand (immediate or from register)
    logic               alu_src_a;  // chooses if the first operand is from register or PC
    logic [XLEN-1:0]    alu_op_a;   // first operand in alu  

//--------------------------------------------------------------------------------
// assignments
//--------------------------------------------------------------------------------

// adders to the program counter for each case (branch or next 32 bit instruction)
assign pc_4         =  pc + 32'd4;
assign pc_target    =  pc + imm_exit; // you need a separate target, at branches the alu is occupied by 
                                      // the comparison

// multiplexer to select the correct PC (using and gate between branch and zero flag)
always_comb begin
    if (jalr) begin
        pc_next = {alu_result[XLEN-1:1],1'b0};
    end else if ((branch &&branch_taken) || jump ) begin 
        pc_next = pc_target;
    end else begin
        pc_next = pc_4;
    end
end

// branch choice
always_comb begin
    case (inst[14:12]) 
        3'b000:  branch_taken = zero_flag; // BE
        3'b001:  branch_taken = !zero_flag; // BNE
        3'b100:  branch_taken =($signed(rs1_data)<$signed(rs2_data))? '1:'0;     //BLT (a<b)
        3'b101:  branch_taken =($signed(rs1_data)>=$signed(rs2_data))? '1:'0;     //BGE (a>=b)
        3'b110:  branch_taken =($unsigned(rs1_data)<$unsigned(rs2_data))? '1:'0;        //BLTU (|a|<|b|)
        3'b111:  branch_taken = ($unsigned(rs1_data)>=$unsigned(rs2_data))? '1:'0;  //BGEU (|a|>=|b|)
        default: branch_taken = 1'b0; 
    endcase

end


// multiplexer to select correct alu second operand
assign alu_op_a = (alu_src_a)? pc:rs1_data;


// multiplexer to select the correct alu second operand
assign  alu_src_b = (alu_sel)? imm_exit: rs2_data; 


// multiplexer to enable result source

always_comb begin
    case (result_src)
        2'b00:  register_wdata = alu_result;
        2'b01:  register_wdata = dmem_rdata;
        2'b10:  register_wdata = pc_4;
        default: register_wdata = alu_result;
    endcase
end


assign dmem_addr    =  alu_result ;
assign dmem_wdata   =  rs2_data;

assign dmem_funct3  =   inst[14:12]; // if instruction is not U or J type

//--------------------------------------------------------------------------------
// MODULE INSTANCES
//--------------------------------------------------------------------------------


    // 1) program_counter instance
    program_counter instancepc(
        .clk(clk),              
        .pc_next(pc_next),
        .rset_n(rset_n),
        .pc(pc)
    );

    // 2) control_unit instance (uses only )
    control_unit instancecu (
        .alu_sel(alu_sel),              // connected to the ALU multiplexer
        .branch(branch),                // connected to the AND gate with the zero falg
        .opcode(opcode_e'(inst[6:0])),
        .funct3(inst[14:12]),
        .funct7(inst[31:25]),    
        .mem_write(dmem_we),      // connected to the writeback multiplexer
        .op_alu(op_alu),
        .reg_write(reg_write),
        .result_src(result_src),
        .alu_src_a(alu_src_a),
        .jalr(jalr),
        .jump(jump)    
    );

    //3) imm_gen instance
    imm_gen instanceimm (
        .inst(inst),
        .imm(imm_exit)
    );
    // 4) register files instance

    register_file instancerf (
        .clk(clk),
        .rset_n(rset_n),
        .rs1(inst[19:15]),
        .rs2(inst[24:20]),
        .rd(inst[11:7]),
        .reg_write(reg_write),
        .reg_data1(rs1_data),
        .reg_data2(rs2_data),
        .wdata(register_wdata)
    );

    // 5) alu instance
    ALU_32bit instanceALU (
        .a(alu_op_a),
        .b(alu_src_b),
        .ALU_op(op_alu),
        .out(alu_result),
        .zero(zero_flag)
    );


 endmodule

