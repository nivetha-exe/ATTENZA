
module scaling_unit (
    input [31:0] raw_score,
    output [31:0] scaled_score
);

    assign scaled_score = raw_score >> 1;

endmodule
