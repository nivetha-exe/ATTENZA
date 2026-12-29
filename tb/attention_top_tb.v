
`timescale 1ns / 1ps

module attention_top_tb;

    reg clk, rst, start;

    reg [31:0] q_vec;
    reg [31:0] k1_vec, k2_vec, k3_vec;
    reg [31:0] v1, v2, v3;

    wire [31:0] out0, out1, out2, out3;
    wire done;

    integer passed;
    integer failed;

    attention_top uut (
        .clk(clk),
        .rst(rst),
        .start(start),
        .q_vec(q_vec),
        .k1_vec(k1_vec),
        .k2_vec(k2_vec),
        .k3_vec(k3_vec),
        .v1(v1),
        .v2(v2),
        .v3(v3),
        .out0(out0),
        .out1(out1),
        .out2(out2),
        .out3(out3),
        .done(done)
    );

    always #5 clk = ~clk;

    task run_test;
        input [31:0] expected0;
        input [31:0] expected1;
        input [31:0] expected2;
        input [31:0] expected3;
        input [255:0] test_name;

        begin
            // Wait until all three engines are idle
            wait (uut.score_engine.dp1.state == 0 &&
                  uut.score_engine.dp2.state == 0 &&
                  uut.score_engine.dp3.state == 0);

            @(negedge clk);
            start = 1;

            @(negedge clk);
            start = 0;

            // Wait for the new transaction to begin and finish
            wait(done == 1'b0);
            wait(done == 1'b1);

            #1;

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

        clk = 0;
        rst = 1;
        start = 0;

        passed = 0;
        failed = 0;

        // TEST 1: Original ATTENZA example
        q_vec  = {8'd2, 8'd3, 8'd1, 8'd2};

        k1_vec = {8'd1, 8'd2, 8'd2, 8'd1};
        k2_vec = {8'd1, 8'd1, 8'd1, 8'd1};
        k3_vec = {8'd2, 8'd2, 8'd2, 8'd2};

        v1 = {8'd4, 8'd3, 8'd2, 8'd1};
        v2 = {8'd8, 8'd7, 8'd6, 8'd5};
        v3 = {8'd12, 8'd11, 8'd10, 8'd9};

        repeat(2) @(negedge clk);
        rst = 0;

        run_test(7, 8, 9, 10, "Original attention example");

        // TEST 2: Zero query produces equal attention weights
        q_vec = 32'd0;

        run_test(5, 6, 7, 8, "Zero query and equal weights");

        // TEST 3: Original scores, different value vectors
        q_vec = {8'd2, 8'd3, 8'd1, 8'd2};

        v1 = {8'd40, 8'd30, 8'd20, 8'd10};
        v2 = {8'd80, 8'd70, 8'd60, 8'd50};
        v3 = {8'd120, 8'd110, 8'd100, 8'd90};

        run_test(79, 89, 99, 109, "Different value vectors");

        // TEST 4: Highest attention score is now score1
        k1_vec = {8'd2, 8'd2, 8'd2, 8'd2};
        k2_vec = {8'd1, 8'd2, 8'd2, 8'd1};
        k3_vec = {8'd1, 8'd1, 8'd1, 8'd1};

        v1 = {8'd4, 8'd3, 8'd2, 8'd1};
        v2 = {8'd8, 8'd7, 8'd6, 8'd5};
        v3 = {8'd12, 8'd11, 8'd10, 8'd9};

        run_test(1, 2, 3, 4, "Highest score in first position");

        // TEST 5: Reset and run again
        @(negedge clk);
        rst = 1;

        repeat(2) @(negedge clk);
        rst = 0;

        q_vec = {8'd2, 8'd3, 8'd1, 8'd2};

        k1_vec = {8'd1, 8'd2, 8'd2, 8'd1};
        k2_vec = {8'd1, 8'd1, 8'd1, 8'd1};
        k3_vec = {8'd2, 8'd2, 8'd2, 8'd2};

        run_test(7, 8, 9, 10, "Successful computation after reset");

        // FINAL REPORT
        $display("--------------------------------");
        $display("ATTENZA INTEGRATION REGRESSION");
        $display("Passed: %0d", passed);
        $display("Failed: %0d", failed);
        $display("--------------------------------");

        if (failed == 0)
            $display("ATTENZA INTEGRATION PASSED!");
        else
            $display("ATTENZA INTEGRATION FAILED!");

        $finish;
    end

    initial begin
        #10000;
        $display("TIMEOUT: Check ATTENZA integration!");
        $finish;
    end

endmodule
