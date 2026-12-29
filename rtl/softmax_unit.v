
module softmax_unit (
    input [31:0] score1,
    input [31:0] score2,
    input [31:0] score3,

    output reg [7:0] weight1,
    output reg [7:0] weight2,
    output reg [7:0] weight3
);

    reg [31:0] max_score;
    reg [31:0] d1, d2, d3;

    reg [15:0] e1, e2, e3;
    reg [17:0] sum;

    reg [23:0] numerator1, numerator2, numerator3;
    reg [7:0] base1, base2, base3;
    reg [8:0] base_sum;
    reg [8:0] remainder;

    function [15:0] exp_lut;
        input [31:0] diff;
        begin
            case (diff)
                0: exp_lut = 256;
                1: exp_lut = 94;
                2: exp_lut = 35;
                3: exp_lut = 13;
                4: exp_lut = 5;
                5: exp_lut = 2;
                6: exp_lut = 1;
                default: exp_lut = 0;
            endcase
        end
    endfunction

    always @(*) begin

        max_score = score1;

        if (score2 > max_score)
            max_score = score2;

        if (score3 > max_score)
            max_score = score3;

        d1 = max_score - score1;
        d2 = max_score - score2;
        d3 = max_score - score3;

        e1 = exp_lut(d1);
        e2 = exp_lut(d2);
        e3 = exp_lut(d3);

        sum = e1 + e2 + e3;

        // Explicitly widened multiplication
        numerator1 = {8'b0, e1} * 24'd255;
        numerator2 = {8'b0, e2} * 24'd255;
        numerator3 = {8'b0, e3} * 24'd255;

        base1 = numerator1 / sum;
        base2 = numerator2 / sum;
        base3 = numerator3 / sum;

        base_sum = {1'b0, base1}
                 + {1'b0, base2}
                 + {1'b0, base3};

        remainder = 9'd255 - base_sum;

        weight1 = base1;
        weight2 = base2;
        weight3 = base3;

        // Distribute rounding remainder to the maximum score
        if (score1 >= score2 && score1 >= score3)
            weight1 = base1 + remainder;
        else if (score2 >= score3)
            weight2 = base2 + remainder;
        else
            weight3 = base3 + remainder;

    end

endmodule
