
`timescale 1ns / 1ps

module dot_product_engine_tb;

    reg clk, rst, start;
    reg [31:0] q_vec, k_vec;

    wire [31:0] raw_score;
    wire [31:0] scaled_score;
    wire done;

    integer passed;
    integer failed;
    integer cycles;

    dot_product_engine uut (
        .clk(clk),
        .rst(rst),
        .start(start),
        .q_vec(q_vec),
        .k_vec(k_vec),
        .raw_score(raw_score),
        .scaled_score(scaled_score),
        .done(done)
    );

    // CLOCK GENERATION
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // CHECK RESULTS
    task check_result;
        input [31:0] expected_raw;
        input [31:0] expected_scaled;
        input [200*8-1:0] test_name;

        begin
            if (raw_score === expected_raw &&
                scaled_score === expected_scaled &&
                done === 1'b1) begin

                $display("PASS: %0s | RAW=%0d SCALED=%0d",
                         test_name, raw_score, scaled_score);
                passed = passed + 1;
            end
            else begin

                $display("FAIL: %0s", test_name);
                $display("RAW=%0d EXPECTED=%0d",
                         raw_score, expected_raw);
                $display("SCALED=%0d EXPECTED=%0d",
                         scaled_score, expected_scaled);
                $display("DONE=%b", done);

                failed = failed + 1;
            end
        end
    endtask

    // RUN ONE DOT PRODUCT TRANSACTION
    task run_test;
        input [31:0] q;
        input [31:0] k;
        input [31:0] expected_raw;
        input [31:0] expected_scaled;
        input [200*8-1:0] test_name;

        begin
            // Wait until previous transaction returns to IDLE
            wait (uut.state == 2'd0);
            @(negedge clk);

            q_vec = q;
            k_vec = k;
            start = 1;

            // One-cycle start pulse
            @(negedge clk);
            start = 0;

// First wait for the old done signal to clear
cycles = 0;

while ((done !== 1'b0) && cycles < 10) begin
    @(posedge clk);
    #1;
    cycles = cycles + 1;
end

// Now wait for the new transaction to complete
cycles = 0;

while ((done !== 1'b1) && cycles < 10) begin
    @(posedge clk);
    #1;
    cycles = cycles + 1;
end

#1;

            if (done === 1'b1)
                check_result(expected_raw, expected_scaled, test_name);
            else begin
                $display("FAIL: %0s - TIMEOUT", test_name);
                failed = failed + 1;
            end

            // Wait until FSM returns to IDLE
            wait (uut.state == 2'd0);
            @(negedge clk);
        end
    endtask

    initial begin

        passed = 0;
        failed = 0;
        cycles = 0;

        rst = 1;
        start = 0;
        q_vec = 0;
        k_vec = 0;

        // INITIAL RESET
        repeat (2) @(posedge clk);
        #1;
        rst = 0;

        // 1. ORIGINAL DOT PRODUCT
        run_test(
            {8'd2,8'd3,8'd1,8'd2},
            {8'd1,8'd2,8'd2,8'd1},
            32'd12,
            32'd6,
            "ORIGINAL DOT PRODUCT"
        );

        // 2. BYTE ORDER VERIFICATION
        run_test(
            {8'd4,8'd3,8'd2,8'd1},
            {8'd8,8'd7,8'd6,8'd5},
            32'd70,
            32'd35,
            "BYTE ORDER VERIFICATION"
        );

        // 3. ZERO INPUT
        run_test(
            32'd0,
            32'd0,
            32'd0,
            32'd0,
            "ZERO INPUT"
        );

        // 4. MAXIMUM INPUT VALUES
        run_test(
            32'hFFFFFFFF,
            32'hFFFFFFFF,
            32'd260100,
            32'd130050,
            "MAXIMUM INPUT VALUES"
        );

        // 5. RESET DURING COMPUTATION
        @(negedge clk);
        q_vec = {8'd2,8'd3,8'd1,8'd2};
        k_vec = {8'd1,8'd2,8'd2,8'd1};
        start = 1;

        @(negedge clk);
        start = 0;

        // Allow partial accumulation
        repeat (2) @(negedge clk);

        // Assert reset
        rst = 1;
        @(posedge clk);
        #1;

        if (raw_score === 32'd0 && done === 1'b0) begin
            $display("PASS: RESET DURING COMPUTATION");
            passed = passed + 1;
        end
        else begin
            $display("FAIL: RESET DURING COMPUTATION");
            $display("RAW=%0d DONE=%b", raw_score, done);
            failed = failed + 1;
        end

        @(negedge clk);
        rst = 0;

        // 6. RESTART AFTER RESET
        run_test(
            {8'd2,8'd3,8'd1,8'd2},
            {8'd1,8'd2,8'd2,8'd1},
            32'd12,
            32'd6,
            "RESTART AFTER RESET"
        );

        // FINAL SUMMARY
        $display("--------------------------------");
        $display("DOT PRODUCT ENGINE TEST SUMMARY");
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
