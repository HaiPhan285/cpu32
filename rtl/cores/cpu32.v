module cpu32(
    input clk, rst,
    output [7:0] pc,
    output halted
);

    wire [31:0] instruction_word;
    wire [1:0] rd, rs;
    wire [31:0] immediate;
    wire [7:0] address;

    wire [3:0] alu_sel;
    wire [1:0] writeback_sel;
    wire reg_write, mem_write;
    wire jump, jump_if_zero;

    wire [31:0] rd_value, rs_value;
    wire [31:0] alu_result, memory_value;

    reg [31:0] writeback_data;
    reg [7:0] next_pc;

    program_counter pc_reg(
        .clk(clk),
        .rst(rst),
        .next_pc(next_pc),
        .pc_counter(pc)
    );

    instruction instruction_mem(
        .pc_connect(pc),
        .instruction_out(instruction_word)
    );

    decoder decode(
        .control(instruction_word),
        .opcode(),
        .rd(rd),
        .rs(rs),
        .immediate(immediate),
        .address(address),
        .alu_sel(alu_sel),
        .writeback_sel(writeback_sel),
        .reg_write(reg_write),
        .mem_write(mem_write),
        .jump(jump),
        .jump_if_zero(jump_if_zero),
        .halt(halted)
    );

    register_file registers(
        .clk(clk),
        .rst(rst),
        .write_enable(reg_write && rst),
        .read_add_1(rd),
        .read_add_2(rs),
        .write_add(rd),
        .write_data(writeback_data),
        .read_data_1(rd_value),
        .read_data_2(rs_value)
    );

    alu execute(
        .A(rd_value),
        .B(rs_value),
        .ALU_Sel(alu_sel),
        .ALU_Out(alu_result),
        .carry_out()
    );

    data_memory data_mem(
        .clk(clk),
        .mem_write(mem_write && rst),
        .address(address),
        .write_data(rd_value),
        .read_data(memory_value)
    );

    always @(*)
    begin
        case (writeback_sel)
            2'b01: writeback_data = immediate;
            2'b10: writeback_data = memory_value;
            default: writeback_data = alu_result;
        endcase
    end

    always @(*)
    begin
        if (halted)
            next_pc = pc;
        else if (jump || (jump_if_zero && rd_value == 32'd0))
            next_pc = address;
        else
            next_pc = pc + 8'd1;
    end

endmodule