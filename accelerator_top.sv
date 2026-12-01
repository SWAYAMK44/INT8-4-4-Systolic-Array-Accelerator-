module accelerator_top (
    input logic clk,
    input logic rst,

    // External control
    input logic start,
    input logic load_valid,

    // Input data
    input logic [3:0] load_index,
    input logic signed [7:0] load_a,
    input logic signed [7:0] load_b,

    // Status
    output logic busy,
    output logic done,

    // Result matrix
    output logic [3:0][3:0][31:0] result
);

    // ------------------------------------------------
    // Internal buffer connections
    // ------------------------------------------------

    logic [15:0][7:0] a_mem;
    logic [15:0][7:0] b_mem;

    logic input_write_en;

    // ------------------------------------------------
    // Controller signals
    // ------------------------------------------------

    logic array_en;
    logic array_clear;

    logic [3:0] compute_cycle;

    logic result_write_en;
    logic [3:0] result_addr;

    // ------------------------------------------------
    // Systolic array connections
    // ------------------------------------------------

    logic [3:0][7:0] a_feed;
    logic [3:0][7:0] b_feed;

    logic [3:0][3:0][31:0] c_out;

    integer i;
    integer j;

    // ------------------------------------------------
    // Input buffer A
    // ------------------------------------------------

    input_buffer buffer_A (
        .clk(clk),
        .rst(rst),
        .write_en(input_write_en),
        .write_addr(load_index),
        .data_in(load_a),
        .data_out(a_mem)
    );

    // ------------------------------------------------
    // Input buffer B
    // ------------------------------------------------

    input_buffer buffer_B (
        .clk(clk),
        .rst(rst),
        .write_en(input_write_en),
        .write_addr(load_index),
        .data_in(load_b),
        .data_out(b_mem)
    );

    // ------------------------------------------------
    // Controller
    // ------------------------------------------------

    accelerator_controller controller (
        .clk(clk),
        .rst(rst),

        .start(start),
        .load_valid(load_valid),

        .busy(busy),
        .done(done),

        .input_write_en(input_write_en),

        .array_en(array_en),
        .array_clear(array_clear),
        .compute_cycle(compute_cycle),

        .result_write_en(result_write_en),
        .result_addr(result_addr)
    );

    // ------------------------------------------------
    // Generate systolic input skewing
    // ------------------------------------------------

    always_comb begin

        a_feed = '0;
        b_feed = '0;

        for (i = 0; i < 4; i++) begin

            // A[i][k] enters at cycle k+i
            if ((compute_cycle >= i) &&
                (compute_cycle < i + 4)) begin

                a_feed[i] =
                    $signed(a_mem[i*4 + (compute_cycle-i)]);

            end

            // B[k][j] enters at cycle k+j
            if ((compute_cycle >= i) &&
                (compute_cycle < i + 4)) begin

                b_feed[i] =
                    $signed(b_mem[(compute_cycle-i)*4 + i]);

            end

        end
    end

    // ------------------------------------------------
    // Systolic array
    // ------------------------------------------------

    systolic_array #(
        .N(4)
    ) array_inst (
        .clk(clk),
        .rst(rst),
        .en(array_en),
        .clear_acc(array_clear),

        .a_in(a_feed),
        .b_in(b_feed),

        .c_out(c_out)
    );

    // ------------------------------------------------
    // Output buffer
    // ------------------------------------------------

    always_ff @(posedge clk) begin

        if (rst) begin
            result <= '0;
        end

        else if (result_write_en) begin

            result[result_addr / 4][result_addr % 4]
                <= c_out[result_addr / 4][result_addr % 4];

        end

    end

endmodule
