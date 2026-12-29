
module weighted_sum_engine (
    input [7:0] weight1, weight2, weight3,
    input [31:0] v1, v2, v3,

    output [31:0] out0, out1, out2, out3
);

    wire [15:0] p10, p20, p30;
    wire [15:0] p11, p21, p31;
    wire [15:0] p12, p22, p32;
    wire [15:0] p13, p23, p33;

    wire [17:0] sum0, sum1, sum2, sum3;

    // Element 0
    assign p10 = weight1 * v1[7:0];
    assign p20 = weight2 * v2[7:0];
    assign p30 = weight3 * v3[7:0];
    assign sum0 = {2'b0,p10} + {2'b0,p20} + {2'b0,p30};

    // Element 1
    assign p11 = weight1 * v1[15:8];
    assign p21 = weight2 * v2[15:8];
    assign p31 = weight3 * v3[15:8];
    assign sum1 = {2'b0,p11} + {2'b0,p21} + {2'b0,p31};

    // Element 2
    assign p12 = weight1 * v1[23:16];
    assign p22 = weight2 * v2[23:16];
    assign p32 = weight3 * v3[23:16];
    assign sum2 = {2'b0,p12} + {2'b0,p22} + {2'b0,p32};

    // Element 3
    assign p13 = weight1 * v1[31:24];
    assign p23 = weight2 * v2[31:24];
    assign p33 = weight3 * v3[31:24];
    assign sum3 = {2'b0,p13} + {2'b0,p23} + {2'b0,p33};

    // Normalize by 255
    assign out0 = sum0 / 255;
    assign out1 = sum1 / 255;
    assign out2 = sum2 / 255;
    assign out3 = sum3 / 255;

endmodule
