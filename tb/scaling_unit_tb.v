
`timescale 1ns / 1ps

module scaling_unit_tb;

    reg [31:0] raw_score;
    wire [31:0] scaled_score;

    integer passed;
    integer failed;

    scaling_unit uut (
        .raw_score(raw_score),
        .scaled_score(scaled_score)
    );

    task check_result;
        input [31:0] test_input;
        input [31:0] expected;
        input [200*8-1:0] test_name;

        begin
            raw_score = test_input;
            #10;

            if (scaled_score === expected) begin
                $display("PASS: %0s | INPUT=%0d OUTPUT=%0d",
                         test_name, raw_score, scaled_score);
                passed = passed + 1;
            end
            else begin
                $display("FAIL: %0s", test_name);
                $display("INPUT=%0d EXPECTED=%0d ACTUAL=%0d",
                         raw_score, expected, scaled_score);
                failed = failed + 1;
            end
        end
    endtask

    initial begin

        passed = 0;
        failed = 0;
        raw_score = 0;

        // 1. ORIGINAL TEST
        check_result(32'd12, 32'd6,
                     "ORIGINAL VALUE");

        // 2. ZERO INPUT
        check_result(32'd0, 32'd0,
                     "ZERO INPUT");

        // 3. ODD INPUT
        check_result(32'd5, 32'd2,
                     "ODD INPUT");

        // 4. EVEN INPUT
        check_result(32'd100, 32'd50,
                     "EVEN INPUT");

        // 5. INPUT OF ONE
        check_result(32'd1, 32'd0,
                     "MINIMUM INPUT");

        // 6. MAXIMUM 32-BIT INPUT
        check_result(32'hFFFFFFFF, 32'h7FFFFFFF,
                     "MAXIMUM INPUT");

        // 7. LARGE VALUE
        check_result(32'd1000000, 32'd500000,
                     "LARGE INPUT");

        // FINAL SUMMARY
        $display("--------------------------------");
        $display("SCALING UNIT TEST SUMMARY");
        $display("PASSED = %0d", passed);
        $display("FAILED = %0d", failed);
        $display("--------------------------------");

        if (failed == 0)
            $display("ALL TESTS PASSED");
        else
            $display("SOME TESTS FAILED");

        $finish;
    end

endmodule
