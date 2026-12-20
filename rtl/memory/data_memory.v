module data_memory(
    input clk,
    input mem_write,
    input [7:0] address,
    input [31:0] write_data,
    output [31:0] read_data
);

    reg [31:0] memory [0:255];

    assign read_data = memory[address];

    always @(posedge clk)
    begin
        if (mem_write)
            memory[address] <= write_data;
    end

endmodule