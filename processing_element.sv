module processing_element (
    input logic clk,
    input logic rst,
    input logic en,
    input logic clear_acc,

    input  logic signed [7:0] a_in,
    input  logic signed [7:0] b_in,

    output logic signed [7:0] a_out,
    output logic signed [7:0] b_out,

    output logic signed [31:0] acc
);

    // Forward A to the right and B downward
    always_ff @(posedge clk) begin
    if (rst || clear_acc) begin
        a_out <= 8'sd0;
        b_out <= 8'sd0;
    end
    else if (en) begin
        a_out <= a_in;
        b_out <= b_in;
    end
end

    // Multiply-accumulate operation
    mac_unit mac (
        .clk(clk),
        .rst(rst),
        .en(en),
        .clear_acc(clear_acc),
        .a(a_in),
        .b(b_in),
        .acc(acc)
    );

endmodule