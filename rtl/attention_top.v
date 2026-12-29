
module attention_top (
    input clk,
    input rst,
    input start,

    input [31:0] q_vec,
    input [31:0] k1_vec,
    input [31:0] k2_vec,
    input [31:0] k3_vec,

    input [31:0] v1,
    input [31:0] v2,
    input [31:0] v3,

    output [31:0] out0,
    output [31:0] out1,
    output [31:0] out2,
    output [31:0] out3,

    output done
);

    wire [31:0] score1, score2, score3;
    wire [7:0] weight1, weight2, weight3;

    // Stage 1: Calculate attention scores
    multi_score_engine score_engine (
        .clk(clk),
        .rst(rst),
        .start(start),
        .q_vec(q_vec),
        .k1_vec(k1_vec),
        .k2_vec(k2_vec),
        .k3_vec(k3_vec),
        .score1(score1),
        .score2(score2),
        .score3(score3),
        .done(done)
    );

    // Stage 2: Generate attention weights
    softmax_unit softmax (
        .score1(score1),
        .score2(score2),
        .score3(score3),
        .weight1(weight1),
        .weight2(weight2),
        .weight3(weight3)
    );

    // Stage 3: Calculate weighted sum
    weighted_sum_engine weighted_sum (
        .weight1(weight1),
        .weight2(weight2),
        .weight3(weight3),
        .v1(v1),
        .v2(v2),
        .v3(v3),
        .out0(out0),
        .out1(out1),
        .out2(out2),
        .out3(out3)
    );

endmodule
