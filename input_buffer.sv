module input_buffer (
    input logic clk,
    input logic rst,

    input logic write_en,
    input logic [3:0] write_addr,
    input logic signed [7:0] data_in,

    output logic [15:0][7:0] data_out
);

    logic [15:0][7:0] mem;

    always_ff @(posedge clk) begin
        if (rst)
            mem <= '0;
        else if (write_en)
            mem[write_addr] <= data_in;
    end

    assign data_out = mem;

endmodule