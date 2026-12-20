module adder_8bit (
    input  [31:0] a,
    input  [31:0] b,
    input        cin,
    output [31:0] sum,
    output       cout
);
    wire [32:0] carry;

    assign carry[0] = cin;

    genvar i;
    generate
        for (i = 0; i < 32; i = i + 1) begin : add_bits
            full_adder fa (
                .a(a[i]),
                .b(b[i]),
                .cin(carry[i]),
                .sum(sum[i]),
                .cout(carry[i + 1])
            );
        end
    endgenerate

    assign cout = carry[32];
endmodule
