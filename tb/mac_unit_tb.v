
`timescale 1ns / 1ps

module mac_unit_tb;

    reg [7:0] A, B;
    reg clk, rst, start, enable;
    reg [7:0] total_ops;

    wire [31:0] acc;
    wire [7:0] count;
    wire done;

    integer passed;
    integer failed;

    mac_unit uut (
        .A(A),
        .B(B),
        .clk(clk),
        .rst(rst),
        .start(start),
        .enable(enable),
        .total_ops(total_ops),
        .acc(acc),
        .count(count),
        .done(done)
    );

    // CLOCK GENERATION
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // CHECK TASK
    task check_result;
        input [31:0] expected_acc;
        input [7:0] expected_count;
        input expected_done;
        input [200*8-1:0] test_name;
        begin
            if (acc === expected_acc &&
                count === expected_count &&
                done === expected_done) begin
                $display("PASS: %0s | ACC=%0d COUNT=%0d DONE=%b",
                         test_name, acc, count, done);
                passed = passed + 1;
            end
            else begin
                $display("FAIL: %0s | ACC=%0d COUNT=%0d DONE=%b",
                         test_name, acc, count, done);
                $display("EXPECTED: ACC=%0d COUNT=%0d DONE=%b",
                         expected_acc, expected_count, expected_done);
                failed = failed + 1;
            end
        end
    endtask

    initial begin

        passed = 0;
        failed = 0;

        rst = 1;
        start = 0;
        enable = 0;
        A = 0;
        B = 0;
        total_ops = 3;

        // 1. INITIAL RESET
        @(posedge clk);
        #1;
        check_result(0, 0, 0, "INITIAL RESET");

        rst = 0;

        // 2. FIRST DOT PRODUCT
        start = 1;
        @(posedge clk);
        #1;
        start = 0;

        enable = 1;
        A = 2; B = 3;
        @(posedge clk); #1;

        A = 4; B = 2;
        @(posedge clk); #1;

        A = 5; B = 1;
        @(posedge clk); #1;

        enable = 0;
        check_result(19, 3, 1, "FIRST DOT PRODUCT");

        // 3. SECOND DOT PRODUCT / RESTART
        start = 1;
        @(posedge clk);
        #1;
        check_result(0, 0, 0, "START RESETS MAC");

        start = 0;
        enable = 1;

        A = 3; B = 3;
        @(posedge clk); #1;

        A = 2; B = 2;
        @(posedge clk); #1;

        A = 1; B = 4;
        @(posedge clk); #1;

        enable = 0;
        check_result(17, 3, 1, "SECOND DOT PRODUCT");

        // 4. PAUSE AND RESUME
        start = 1;
        @(posedge clk);
        #1;
        start = 0;

        enable = 1;
        A = 2; B = 3;
        @(posedge clk); #1;

        A = 4; B = 2;
        @(posedge clk); #1;

        enable = 0;
        check_result(14, 2, 0, "PAUSED STATE");

        repeat (2) @(posedge clk);
        #1;
        check_result(14, 2, 0, "STATE HELD WHILE PAUSED");

        enable = 1;
        A = 5; B = 1;
        @(posedge clk); #1;

        enable = 0;
        check_result(19, 3, 1, "RESUME COMPLETED");

        // 5. SINGLE OPERATION
        start = 1;
        @(posedge clk);
        #1;
        start = 0;

        total_ops = 1;
        A = 3; B = 4;
        enable = 1;

        @(posedge clk);
        #1;
        enable = 0;

        check_result(12, 1, 1, "SINGLE OPERATION");

        // 6. RESET MID-OPERATION
        start = 1;
        @(posedge clk);
        #1;
        start = 0;

        total_ops = 3;
        enable = 1;

        A = 2; B = 3;
        @(posedge clk); #1;

        A = 4; B = 2;
        @(posedge clk); #1;

        rst = 1;
        @(posedge clk);
        #1;

        check_result(0, 0, 0, "RESET MID-OPERATION");

        rst = 0;
        enable = 0;

        // 7. ZERO OPERATIONS: OBSERVE CURRENT RTL BEHAVIOUR
        start = 1;
        @(posedge clk);
        #1;
        start = 0;

        total_ops = 0;
        enable = 1;
        A = 1;
        B = 1;

        repeat (3) @(posedge clk);
        #1;

        check_result(3, 3, 0, "ZERO OPS CURRENT BEHAVIOUR");

        enable = 0;

        // 8. MAXIMUM OPERATION COUNT
        start = 1;
        @(posedge clk);
        #1;
        start = 0;

        total_ops = 255;
        enable = 1;
        A = 1;
        B = 1;

        repeat (254) @(posedge clk);
        #1;

        check_result(254, 254, 0, "MAX OPS BEFORE FINAL");

        @(posedge clk);
        #1;

        enable = 0;
        check_result(255, 255, 1, "MAXIMUM OPERATION COUNT");

        // FINAL SUMMARY
        $display("--------------------------------");
        $display("MAC UNIT TEST SUMMARY");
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
