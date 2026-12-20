module alu (
    input  wire [31:0] A,
    input  wire [31:0] B,
    input  wire [3:0]  ALU_Sel,
    output reg  [31:0] ALU_Out,
    output reg         carry_out
);

    reg [32:0] temp;

    always @(*) begin
        ALU_Out  = 32'b0;
        carry_out = 1'b0;
        temp      = 33'b0;

        case (ALU_Sel)
            4'b0000: begin // Addition
                temp = {1'b0, A} + {1'b0, B};
                ALU_Out = temp[31:0];
                carry_out = temp[32];
            end

            4'b0001: ALU_Out = A - B;
            4'b0010: ALU_Out = A * B;
            4'b0011: ALU_Out = A / B;

            4'b0100: ALU_Out = A << 1;
            4'b0101: ALU_Out = A >> 1;
            4'b0110: ALU_Out = {A[30:0], A[31]};
            4'b0111: ALU_Out = {A[0], A[31:1]};

            4'b1000: ALU_Out = A & B;
            4'b1001: ALU_Out = A | B;
            4'b1010: ALU_Out = A ^ B;
            4'b1011: ALU_Out = ~(A | B);
            4'b1100: ALU_Out = ~(A & B);
            4'b1101: ALU_Out = ~(A ^ B);
            4'b1110: ALU_Out = (A > B)  ? 32'd1 : 32'd0;
            4'b1111: ALU_Out = (A == B) ? 32'd1 : 32'd0;

            default: ALU_Out = 32'b0;
        endcase
    end

endmodule