
`timescale 1ns / 1ps

module weighted_sum_engine_tb;

    reg [7:0] weight1, weight2, weight3;
    reg [31:0] v1, v2, v3;

    wire [31:0] out0, out1, out2, out3;

    integer passed;
    integer failed;

    weighted_sum_engine uut (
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

    task check;
        input [31:0] expected0;
        input [31:0] expected1;
        input [31:0] expected2;
        input [31:0] expected3;
        input [255:0] test_name;
        begin
            #5;
            if (out0 === expected0 &&
                out1 === expected1 &&
                out2 === expected2 &&
                out3 === expected3) begin
                $display("PASS: %s", test_name);
                passed = passed + 1;
            end
            else begin
                $display("FAIL: %s", test_name);
                $display("Expected: [%d, %d, %d, %d]",
                         expected0, expected1, expected2, expected3);
                $display("Actual:   [%d, %d, %d, %d]",
                         out0, out1, out2, out3);
                failed = failed + 1;
            end
        end
    endtask

    initial begin
        passed = 0;
        failed = 0;

        // TEST 1: Original attention example
        weight1 = 30;
        weight2 = 4;
        weight3 = 221;

        v1 = {8'd4, 8'd3, 8'd2, 8'd1};
        v2 = {8'd8, 8'd7, 8'd6, 8'd5};
        v3 = {8'd12, 8'd11, 8'd10, 8'd9};

        check(7, 8, 9, 10, "Original attention example");

        // TEST 2: Only V1 contributes
        weight1 = 255;
        weight2 = 0;
        weight3 = 0;

        check(1, 2, 3, 4, "V1 one-hot selection");

        // TEST 3: Only V2 contributes
        weight1 = 0;
        weight2 = 255;
        weight3 = 0;

        check(5, 6, 7, 8, "V2 one-hot selection");

        // TEST 4: Only V3 contributes
        weight1 = 0;
        weight2 = 0;
        weight3 = 255;

        check(9, 10, 11, 12, "V3 one-hot selection");

        // TEST 5: Equal weights
        weight1 = 85;
        weight2 = 85;
        weight3 = 85;

        v1 = {8'd40, 8'd30, 8'd20, 8'd10};
        v2 = {8'd50, 8'd40, 8'd30, 8'd20};
        v3 = {8'd60, 8'd50, 8'd40, 8'd30};

        check(20, 30, 40, 50, "Equal weight averaging");

        // TEST 6: All weights zero
        weight1 = 0;
        weight2 = 0;
        weight3 = 0;

        check(0, 0, 0, 0, "All zero weights");

        // TEST 7: Maximum input values, normalized weights
        weight1 = 85;
        weight2 = 85;
        weight3 = 85;

        v1 = 32'hFFFFFFFF;
        v2 = 32'hFFFFFFFF;
        v3 = 32'hFFFFFFFF;

        check(255, 255, 255, 255, "Maximum values with normalized weights");

        // TEST 8: Maximum weights and maximum values
        weight1 = 255;
        weight2 = 255;
        weight3 = 255;

        check(765, 765, 765, 765, "Maximum product and sum");

        // TEST 9: Integer division truncation
        weight1 = 128;
        weight2 = 128;
        weight3 = 0;

        v1 = 32'h01010101;
        v2 = 32'h01010101;
        v3 = 32'h00000000;

        check(1, 1, 1, 1, "Integer division truncation");

        // TEST 10: Different values in every byte
        weight1 = 30;
        weight2 = 4;
        weight3 = 221;

        v1 = {8'd100, 8'd50, 8'd25, 8'd10};
        v2 = {8'd20, 8'd40, 8'd60, 8'd80};
        v3 = {8'd5, 8'd15, 8'd30, 8'd120};

        check(106, 29, 19, 16, "Independent byte calculations");
        
        // Final report
        $display("--------------------------------");
        $display("WEIGHTED SUM ENGINE REGRESSION");
        $display("Passed: %0d", passed);
        $display("Failed: %0d", failed);
        $display("--------------------------------");

        if (failed == 0)
            $display("ALL TESTS PASSED");
        else
            $display("SOME TESTS FAILED");

        $finish;
    end

endmodule
