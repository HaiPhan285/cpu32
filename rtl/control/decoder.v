module decoder(
    input  [31:0] control,

    output [3:0] opcode,
    output [1:0] rd,
    output [1:0] rs,
    output [31:0] immediate,
    output [7:0] address,

    output reg [3:0] alu_sel,
    output reg [1:0] writeback_sel,
    output reg reg_write,
    output reg mem_write,
    output reg jump,
    output reg jump_if_zero,
    output reg halt
);

    assign opcode    = control[31:28];
    assign rd        = control[27:26];
    assign rs        = control[25:24];
    assign immediate = {8'b0, control[23:0]};
    assign address   = control[7:0];

    always @(*)
    begin
        alu_sel       = 4'h0;
        writeback_sel = 2'b00;  // Write back the ALU result
        reg_write     = 1'b0;
        mem_write     = 1'b0;
        jump          = 1'b0;
        jump_if_zero  = 1'b0;
        halt          = 1'b0;

        case (opcode)
            4'h1: begin  // LDI Rd, value
                writeback_sel = 2'b01;
                reg_write = 1'b1;
            end

            4'h2: begin  // ADD Rd, Rs
                alu_sel = 4'h0;
                reg_write = 1'b1;
            end

            4'h3: begin  // SUB Rd, Rs
                alu_sel = 4'h1;
                reg_write = 1'b1;
            end

            4'h4: begin  // AND Rd, Rs
                alu_sel = 4'h8;
                reg_write = 1'b1;
            end

            4'h5: begin  // OR Rd, Rs
                alu_sel = 4'h9;
                reg_write = 1'b1;
            end

            4'h6: begin  // XOR Rd, Rs
                alu_sel = 4'hA;
                reg_write = 1'b1;
            end

            4'h7: begin  // LOAD Rd, address
                writeback_sel = 2'b10;
                reg_write = 1'b1;
            end

            4'h8: mem_write    = 1'b1;  // STORE Rd, address
            4'h9: jump         = 1'b1;  // JMP address
            4'hA: jump_if_zero = 1'b1;  // JZ Rd, address
            4'hF: halt         = 1'b1;  // HALT

            default: begin end  // Keep the defaults above
        endcase
    end
endmodule
