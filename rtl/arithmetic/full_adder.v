module full_adder(
    input a,
    input b,
    input cin,
    output sum,
    output cout

);
    wire s1;
    wire c1;
    wire c2;

    // First Half Adder: adds A and B
    half_adder ha1 (
        .a     (a),
        .b     (b),
        .sum   (s1),
        .carry (c1)
    );

    // Second Half Adder: adds partial sum (s1) and Carry-In (cin)
    half_adder ha2 (
        .a     (s1),
        .b     (cin),
        .sum   (sum),
        .carry (c2)
    );

    // OR Gate: combines the two partial carries
    assign cout = c1 | c2;

endmodule