module systolic_array #(
    parameter N = 4
)(
    input logic clk,
    input logic rst,
    input logic en,
    input logic clear_acc,

    // Packed input arrays
    input logic [N-1:0][7:0] a_in,
    input logic [N-1:0][7:0] b_in,

    // Packed output matrix
    output logic [N-1:0][N-1:0][31:0] c_out
);

    logic signed [7:0] a_bus [0:N-1][0:N];
    logic signed [7:0] b_bus [0:N][0:N-1];

    genvar i, j;

    // Boundary connections
    generate
        for (i = 0; i < N; i++) begin : ROW_INPUTS
            assign a_bus[i][0] = $signed(a_in[i]);
        end

        for (j = 0; j < N; j++) begin : COL_INPUTS
            assign b_bus[0][j] = $signed(b_in[j]);
        end
    endgenerate

    // Processing element array
    generate
        for (i = 0; i < N; i++) begin : ROW
            for (j = 0; j < N; j++) begin : COL

                processing_element pe (
                    .clk(clk),
                    .rst(rst),
                    .en(en),
                    .clear_acc(clear_acc),

                    .a_in(a_bus[i][j]),
                    .b_in(b_bus[i][j]),

                    .a_out(a_bus[i][j+1]),
                    .b_out(b_bus[i+1][j]),

                    .acc(c_out[i][j])
                );

            end
        end
    endgenerate

endmodule