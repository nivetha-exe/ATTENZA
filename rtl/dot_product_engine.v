
module dot_product_engine (
    input clk,
    input rst,
    input start,

    input [31:0] q_vec,
    input [31:0] k_vec,

    output [31:0] raw_score,
    output [31:0] scaled_score,
    output done
);

    reg [1:0] index;
    reg [1:0] state;

    wire [7:0] A;
    wire [7:0] B;

    wire mac_start;
    wire mac_enable;
    wire [7:0] count;
    wire mac_done;
    wire [31:0] mac_acc;

    localparam IDLE   = 2'd0;
    localparam INIT   = 2'd1;
    localparam RUN    = 2'd2;
    localparam FINISH = 2'd3;

    assign A = q_vec[index*8 +: 8];
    assign B = k_vec[index*8 +: 8];

    assign mac_start = (state == INIT);
    assign mac_enable = (state == RUN);

    assign raw_score = mac_acc;
    assign done = mac_done;

    mac_unit mac (
        .A(A),
        .B(B),
        .clk(clk),
        .rst(rst),
        .start(mac_start),
        .enable(mac_enable),
        .total_ops(8'd4),
        .acc(mac_acc),
        .count(count),
        .done(mac_done)
    );

    scaling_unit scale (
        .raw_score(raw_score),
        .scaled_score(scaled_score)
    );

    always @(posedge clk) begin
        if (rst) begin
            state <= IDLE;
            index <= 0;
        end
        else begin
            case (state)

                IDLE: begin
                    if (start)
                        state <= INIT;
                end

                INIT: begin
                    index <= 0;
                    state <= RUN;
                end

                RUN: begin
                    if (mac_done)
                        state <= FINISH;
                    else
                        index <= index + 1'b1;
                end

                FINISH: begin
                    if (!start)
                        state <= IDLE;
                end

            endcase
        end
    end

endmodule
