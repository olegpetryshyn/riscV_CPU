//==========================================================================================
// name: data_memory
// function: describes the behaviour of the memory containing data.
// It is divided in 2 parts:
// 1) Asyncronous reading (the data memory is always read)
// 2) Syncronous writing (the data memory is written on only if the write 
// enable is set)
//
// The memory must be:
// - byte indexed: can be
// - little endian: less significant bit are represented in the lower indexes
//  
//==========================================================================================

module data_memory import isa_pkg::*;
(
    input logic clk,                       // clk source
    input logic we,                        // write enable (dmem_we) 
    input logic     [XLEN-1:0] address,    // dmem_address
    input logic     [XLEN-1:0] wdata,      // dmem_wdata
    input logic     [2:0] funct3,          // distinguishes different operations  
    output logic    [XLEN-1:0] rdata       // dmem_rdata
);  

// internal wires & registers
logic [1:0] offset;                             // used to index the memory 
logic [XLEN-1:0] memory_data [0: MEM_DEPTH-1];  // the memory is organized like a 32 word array
localparam int ADDR_W = $clog2(MEM_DEPTH);      // takes rounded log2 of memory to find how many bits are necessary for address
logic [ADDR_W-1:0] word_addr;


assign word_addr = address[ADDR_W+1:2]; 
assign offset = address [1:0];                 // byte selection


    //syncronous writing (only on clk edge)
    always_ff @(posedge clk) begin          // STORE type operation
        if (we) begin
            // using 32 bit blocks (so the two Less significant bits aren't used)
        
            case (funct3)                   
                3'b000: begin   // SB (8bit)
                    case (offset)
                        2'b00: memory_data [word_addr][7:0] <= wdata[7:0];
                        2'b01: memory_data [word_addr][15:8] <= wdata[7:0];
                        2'b10: memory_data [word_addr][23:16] <= wdata[7:0];
                        2'b11: memory_data [word_addr][31:24] <= wdata[7:0];
                        default: memory_data [word_addr][7:0] <= wdata[7:0];
                    endcase
                end  
                3'b001: begin   // SH (16 bit) 
                      
                    case (offset[1])
                        1'b0: memory_data [word_addr][15:0] <= wdata[15:0];
                        1'b1: memory_data [word_addr][31:16] <= wdata[15:0];
                        default: memory_data [word_addr][15:0] <= wdata[15:0];
                    endcase
                end
                3'b010: memory_data [word_addr] <= wdata;       // SW (32 bit) 
                default:  memory_data [word_addr] <= wdata;      
            endcase
        end
    end

    // asyncronous reading
    always_comb  begin              // L tipe operation
        case (funct3)
            3'b000: begin   // LB (8 bit sign extended)
                 case (offset)
                         
                    2'b00: rdata = {{24{memory_data [word_addr][7]}},memory_data [word_addr][7:0]};
                    2'b01: rdata = {{24{memory_data [word_addr][15]}},memory_data [word_addr][15:8]};
                    2'b10: rdata = {{24{memory_data [word_addr][23]}},memory_data [word_addr][23:16]}; 
                    2'b11: rdata = {{24{memory_data [word_addr][31]}},memory_data [word_addr][31:24]}; 
                    default: rdata = {{24{memory_data [word_addr][7]}},memory_data [word_addr][7:0]};
                    endcase
            end
            3'b001: begin       // LH (16 bit sign extended)
                case (offset [1])
                        1'b0: rdata = {{16{memory_data [word_addr][15]}},memory_data [word_addr][15:0]};
                        1'b1: rdata = {{16{memory_data [word_addr][31]}},memory_data [word_addr][31:16]};
                        default: rdata = {{16{memory_data [word_addr][15]}},memory_data [word_addr][15:0]}; 
                    endcase
            end
            3'b010:rdata = memory_data [word_addr]; // LW (32 bit)
            3'b100: begin
                case (offset) //LBU (8bit zero extended to 32)
                   2'b00: rdata = {{24{1'b0}}, memory_data [word_addr][7:0]};
                        2'b01: rdata = {{24{1'b0}},memory_data [word_addr][15:8]};
                        2'b10: rdata = {{24{1'b0}},memory_data [word_addr][23:16]}; 
                        2'b11: rdata = {{24{1'b0}},memory_data [word_addr][31:24]}; 
                        default: rdata = {{24{1'b0}},memory_data [word_addr][7:0]};
                endcase
            end
            3'b101: begin   //LBU (16 bit zero extended to 32)
                 case (offset [1]) 
                        1'b0: rdata = {{16{1'b0}},memory_data [word_addr][15:0]};
                        1'b1: rdata = {{16{1'b0}}, memory_data [word_addr][31:16]};
                        default: rdata = {{16{1'b0}},memory_data [word_addr][15:0]}; 
                        
                endcase
            end
            default: rdata = memory_data [word_addr]; // LW (32 bit)
        endcase
    end

endmodule



