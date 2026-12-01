module mac_unit(
    input clk,
    input rst,
    input en,
    input clear_acc,

    input signed [7:0] a,
    input signed [7:0] b,

    output reg signed [31:0] acc
);

    wire signed [15:0] product;
    wire signed [31:0] product_extended;

    assign product = a * b;

    // Sign-extend 16-bit product to 32 bits
    assign product_extended = {{16{product[15]}}, product};

    always @(posedge clk)
    begin
        if (rst) begin
            acc <= 32'sd0;
        end
        else if (clear_acc) begin
            acc <= 32'sd0;
        end
        else if (en) begin
            acc <= acc + product_extended;
        end
        // No else: acc retains its previous value
    end

endmodule