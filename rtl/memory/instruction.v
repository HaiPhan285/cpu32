module instruction(
    input [7:0] pc_connect,
    output [31:0] instruction_out
);
    reg [31:0] memory [0:255];
    integer address;

    initial begin
        // The demo executes NOPs until it reaches HALT at address 5.
        for (address = 0; address < 256; address = address + 1)
            memory[address] = 32'h00000000;
        memory[5] = 32'hF0000000;
    end

    assign instruction_out = memory[pc_connect];
endmodule
