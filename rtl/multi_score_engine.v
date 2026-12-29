
module multi_score_engine (
    input clk,
    input rst,
    input start,

    input [31:0] q_vec,
    input [31:0] k1_vec,
    input [31:0] k2_vec,
    input [31:0] k3_vec,

    output [31:0] score1,
    output [31:0] score2,
    output [31:0] score3,

    output done
);

    wire done1, done2, done3;

    dot_product_engine dp1 (
        .clk(clk),
        .rst(rst),
        .start(start),
        .q_vec(q_vec),
        .k_vec(k1_vec),
        .raw_score(),
        .scaled_score(score1),
        .done(done1)
    );

    dot_product_engine dp2 (
        .clk(clk),
        .rst(rst),
        .start(start),
        .q_vec(q_vec),
        .k_vec(k2_vec),
        .raw_score(),
        .scaled_score(score2),
        .done(done2)
    );

    dot_product_engine dp3 (
        .clk(clk),
        .rst(rst),
        .start(start),
        .q_vec(q_vec),
        .k_vec(k3_vec),
        .raw_score(),
        .scaled_score(score3),
        .done(done3)
    );

    assign done = done1 & done2 & done3;

endmodule
