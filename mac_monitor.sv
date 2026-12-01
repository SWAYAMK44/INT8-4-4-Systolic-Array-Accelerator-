module mac_monitor (
    input logic clk,
    input logic rst,
    input logic en,
    input logic clear_acc,
    input logic signed [7:0] a,
    input logic signed [7:0] b,
    input logic signed [31:0] acc
);

    always @(posedge clk) begin
        #1;
        $display(
            "MONITOR: rst=%0b en=%0b clear=%0b a=%0d b=%0d acc=%0d",
            rst, en, clear_acc, a, b, acc
        );
    end

endmodule
