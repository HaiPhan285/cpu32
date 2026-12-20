
/*
* A flip-flop stores one bit
* a register is the group of bits that stores a value
* type of flip flop:
*   D (data/delay):
*   T (toggle):
*   JK:
*   SR:
*/

/*
- 4 registers: R0, R1, R2, and R3
- 8 bits per register
- 2 read ports: read two selected registers during the cycle
- 1 write port: write to one selected register on the rising clock edge
- 2-bit addresses: select one of the four registers
*/
module register_file(
    input clk,
    input rst,
    input write_enable,
    input [1:0] read_add_1,
    input [1:0] read_add_2,
    input [1:0] write_add,
    input [31:0] write_data,
    output [31:0] read_data_1,
    output [31:0] read_data_2
);
    reg [31:0] registers [0:3];

    assign read_data_1 = registers[read_add_1];
    assign read_data_2 = registers[read_add_2];

    always @(posedge clk) begin
        if (!rst) begin
            registers[0] <= 32'b0;
            registers[1] <= 32'b0;
            registers[2] <= 32'b0;
            registers[3] <= 32'b0;
        end else if (write_enable) begin
            registers[write_add] <= write_data;
        end
    end
endmodule
