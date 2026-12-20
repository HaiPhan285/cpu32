module program_counter(
    input clk, rst,
    input [7:0] next_pc,
    output reg [7:0] pc_counter
);

    always @(posedge clk)
    begin
        if (rst == 1'b0)
        begin
            pc_counter <= 8'd0;
        end
        else begin
            pc_counter <= next_pc;
        end
    end

endmodule
