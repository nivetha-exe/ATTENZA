
module mac_unit (
    input [7:0] A,
    input [7:0] B,
    input clk,
    input rst,
    input start,
    input enable,
    input [7:0] total_ops,

    output reg [31:0] acc,
    output reg [7:0] count,
    output reg done
);

    always @(posedge clk) begin

        if (rst) begin
            acc   <= 32'd0;
            count <= 8'd0;
            done  <= 1'b0;
        end

        else if (start) begin
            acc   <= 32'd0;
            count <= 8'd0;

            if (total_ops == 0)
                done <= 1'b1;
            else
                done <= 1'b0;
        end

        else if (enable && !done && (total_ops != 0)) begin

            acc   <= acc + (A * B);
            count <= count + 1'b1;

            if (count == total_ops - 1'b1)
                done <= 1'b1;

        end
    end

endmodule
