`timescale 1ns/1ps

module pe_tb;

    logic clk;
    logic rst;
    logic en;
    logic clear_acc;

    logic signed [7:0] a_in;
    logic signed [7:0] b_in;

    logic signed [7:0] a_out;
    logic signed [7:0] b_out;

    logic signed [31:0] acc;

    // DUT
    processing_element dut (
        .clk(clk),
        .rst(rst),
        .en(en),
        .clear_acc(clear_acc),
        .a_in(a_in),
        .b_in(b_in),
        .a_out(a_out),
        .b_out(b_out),
        .acc(acc)
    );

    // Clock
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // Test stimulus
    initial begin

        rst = 1;
        en = 0;
        clear_acc = 0;
        a_in = 0;
        b_in = 0;

        // Reset
        @(posedge clk);
        #1;

        // First multiplication: 5*3
        @(negedge clk);
        rst = 0;
        en = 1;
        a_in = 5;
        b_in = 3;

        @(posedge clk);
        #1;

        $display("ACC=%0d A_OUT=%0d B_OUT=%0d",
                 acc, a_out, b_out);

        // Second multiplication: 2*4
        @(negedge clk);
        a_in = 2;
        b_in = 4;

        @(posedge clk);
        #1;

        $display("ACC=%0d A_OUT=%0d B_OUT=%0d",
                 acc, a_out, b_out);

        // Hold
        @(negedge clk);
        en = 0;
        a_in = 10;
        b_in = 10;

        @(posedge clk);
        #1;

        $display("HOLD: ACC=%0d A_OUT=%0d B_OUT=%0d",
                 acc, a_out, b_out);

        $display("PE TEST COMPLETED");

        $finish;
    end

    // Waveform
    initial begin
        $dumpfile("pe_wave.vcd");
        $dumpvars(0, pe_tb);
    end

endmodule
