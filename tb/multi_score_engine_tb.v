
`timescale 1ns / 1ps

module multi_score_engine_tb;

    reg clk, rst, start;

    reg [31:0] q_vec;
    reg [31:0] k1_vec, k2_vec, k3_vec;

    wire [31:0] score1, score2, score3;
    wire done;

    integer passed;
    integer failed;
    integer cycles;

    multi_score_engine uut (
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

    // CLOCK GENERATION
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // RUN ONE TRANSACTION AND CHECK ALL THREE SCORES
    task run_test;
        input [31:0] q;
        input [31:0] k1;
        input [31:0] k2;
        input [31:0] k3;
        input [31:0] expected1;
        input [31:0] expected2;
        input [31:0] expected3;
        input [200*8-1:0] test_name;

        begin
            // Ensure all engines are idle
            wait (uut.dp1.state == 2'd0 &&
                  uut.dp2.state == 2'd0 &&
                  uut.dp3.state == 2'd0);

            @(negedge clk);

            q_vec  = q;
            k1_vec = k1;
            k2_vec = k2;
            k3_vec = k3;

            start = 1;

            @(negedge clk);
            start = 0;

            // Wait for previous done to clear
            cycles = 0;

            while (done !== 1'b0 && cycles < 20) begin
                @(posedge clk);
                #1;
                cycles = cycles + 1;
            end

            if (done !== 1'b0) begin
                $display("FAIL: %0s - DONE DID NOT CLEAR",
                         test_name);
                failed = failed + 1;
            end
            else begin

                // Wait for all three engines to finish
                cycles = 0;

                while (done !== 1'b1 && cycles < 20) begin
                    @(posedge clk);
                    #1;
                    cycles = cycles + 1;
                end

                #1;

                if (done === 1'b1 &&
                    score1 === expected1 &&
                    score2 === expected2 &&
                    score3 === expected3) begin

                    $display("PASS: %0s", test_name);
                    $display("SCORE1=%0d SCORE2=%0d SCORE3=%0d",
                             score1, score2, score3);

                    passed = passed + 1;
                end
                else begin

                    $display("FAIL: %0s", test_name);
                    $display("ACTUAL:   %0d %0d %0d",
                             score1, score2, score3);
                    $display("EXPECTED: %0d %0d %0d",
                             expected1, expected2, expected3);
                    $display("DONE=%b", done);

                    failed = failed + 1;
                end

                if (done !== 1'b1)
                    $display("WARNING: COMPLETION TIMEOUT");
            end

            // Wait for all engines to return to IDLE
            wait (uut.dp1.state == 2'd0 &&
                  uut.dp2.state == 2'd0 &&
                  uut.dp3.state == 2'd0);

            @(negedge clk);
        end
    endtask

    initial begin

        passed = 0;
        failed = 0;
        cycles = 0;

        rst = 1;
        start = 0;

        q_vec  = 0;
        k1_vec = 0;
        k2_vec = 0;
        k3_vec = 0;

        // INITIAL RESET
        repeat (2) @(posedge clk);
        #1;
        rst = 0;

        // 1. ORIGINAL INPUTS
        run_test(
            {8'd2,8'd3,8'd1,8'd2},
            {8'd1,8'd2,8'd2,8'd1},
            {8'd1,8'd1,8'd1,8'd1},
            {8'd2,8'd2,8'd2,8'd2},
            32'd6, 32'd4, 32'd8,
            "ORIGINAL INPUTS"
        );

        // 2. BYTE ORDER VERIFICATION
        run_test(
            {8'd4,8'd3,8'd2,8'd1},
            {8'd8,8'd7,8'd6,8'd5},
            {8'd4,8'd3,8'd2,8'd1},
            {8'd1,8'd2,8'd3,8'd4},
            32'd35, 32'd15, 32'd10,
            "BYTE ORDER VERIFICATION"
        );

        // 3. ZERO QUERY
        run_test(
            32'd0,
            32'hFFFFFFFF,
            32'hFFFFFFFF,
            32'hFFFFFFFF,
            32'd0, 32'd0, 32'd0,
            "ZERO QUERY"
        );

        // 4. MAXIMUM INPUT VALUES
        run_test(
            32'hFFFFFFFF,
            32'hFFFFFFFF,
            32'hFFFFFFFF,
            32'hFFFFFFFF,
            32'd130050, 32'd130050, 32'd130050,
            "MAXIMUM INPUT VALUES"
        );

        // 5. RESET DURING COMPUTATION
        @(negedge clk);

        q_vec  = {8'd2,8'd3,8'd1,8'd2};
        k1_vec = {8'd1,8'd2,8'd2,8'd1};
        k2_vec = {8'd1,8'd1,8'd1,8'd1};
        k3_vec = {8'd2,8'd2,8'd2,8'd2};

        start = 1;

        @(negedge clk);
        start = 0;

        repeat (2) @(negedge clk);

        rst = 1;

        @(posedge clk);
        #1;

        if (score1 === 32'd0 &&
            score2 === 32'd0 &&
            score3 === 32'd0 &&
            done === 1'b0) begin

            $display("PASS: RESET DURING COMPUTATION");
            passed = passed + 1;
        end
        else begin

            $display("FAIL: RESET DURING COMPUTATION");
            $display("SCORES: %0d %0d %0d DONE=%b",
                     score1, score2, score3, done);
            failed = failed + 1;
        end

        @(negedge clk);
        rst = 0;

        // 6. RESTART AFTER RESET
        run_test(
            {8'd2,8'd3,8'd1,8'd2},
            {8'd1,8'd2,8'd2,8'd1},
            {8'd1,8'd1,8'd1,8'd1},
            {8'd2,8'd2,8'd2,8'd2},
            32'd6, 32'd4, 32'd8,
            "RESTART AFTER RESET"
        );

        // FINAL SUMMARY
        $display("--------------------------------");
        $display("MULTI SCORE ENGINE TEST SUMMARY");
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
