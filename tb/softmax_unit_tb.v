
`timescale 1ns / 1ps

module softmax_unit_tb;

    reg [31:0] score1, score2, score3;
    wire [7:0] weight1, weight2, weight3;

    integer passed;
    integer failed;

    softmax_unit uut (
        .score1(score1),
        .score2(score2),
        .score3(score3),
        .weight1(weight1),
        .weight2(weight2),
        .weight3(weight3)
    );

    task check_case;
        input [31:0] s1, s2, s3;
        input [7:0] expected1, expected2, expected3;

        begin
            score1 = s1;
            score2 = s2;
            score3 = s3;

            #10;

            $display("Scores: %d, %d, %d", s1, s2, s3);
            $display("Weights: %d, %d, %d",
                     weight1, weight2, weight3);

            if (weight1 == expected1 &&
                weight2 == expected2 &&
                weight3 == expected3 &&
                (weight1 + weight2 + weight3) == 255) begin

                $display("TEST PASSED");
                passed = passed + 1;

            end
            else begin

                $display("TEST FAILED");
                $display("Expected: %d, %d, %d",
                         expected1, expected2, expected3);

                failed = failed + 1;

            end

            $display("-------------------------");
        end
    endtask

    initial begin

        passed = 0;
        failed = 0;

        // 1. Original attention scores
        check_case(6, 4, 8, 30, 4, 221);

        // 2. All scores equal
        check_case(10, 10, 10, 85, 85, 85);

        // 3. Maximum score is score1
        check_case(8, 6, 4, 221, 30, 4);

        // 4. Maximum score is score2
        check_case(4, 8, 6, 4, 221, 30);

        // 5. Maximum score is score3
        check_case(4, 6, 8, 4, 30, 221);

        // 6. Two maximum scores tied
        check_case(8, 8, 6, 120, 119, 16);

        // 7. Difference greater than LUT range
        check_case(0, 0, 7, 0, 0, 255);

        // 8. LUT boundary differences: 5 and 6
        check_case(6, 1, 0, 254, 1, 0);

        // 9. Same relative scores with a large offset
        check_case(106, 104, 108, 30, 4, 221);

        // 10. Large unsigned input values
        check_case(32'hFFFFFFFF,
                   32'hFFFFFFFE,
                   32'hFFFFFFF9,
                   187, 68, 0);

        $display("");
        $display("===== SOFTMAX TEST SUMMARY =====");
        $display("PASSED = %0d", passed);
        $display("FAILED = %0d", failed);

        if (failed == 0)
            $display("ALL TESTS PASSED");
        else
            $display("SOME TESTS FAILED");

        $finish;

    end

endmodule
