
`timescale 1ns/1ps

module design_tb;

    // 1. Testbench signals
    reg clk;
    reg rst;
    reg en;
    reg clear_acc;

    reg signed [7:0] a, b;
    wire signed [31:0] acc;

    integer pass_count;
    integer fail_count;

    reg signed [31:0] expected_acc;

    // 2. DUT instantiation
    mac_unit uut (
        .clk(clk),
        .rst(rst),
        .en(en),
        .clear_acc(clear_acc),
        .a(a),
        .b(b),
        .acc(acc)
    );

    // 3. Clock generation
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // 4. Task to check output
    task check_result;
        input signed [31:0] expected;
        begin
            #1;

            if (acc !== expected) begin
                $display("FAIL: Expected=%0d, Actual=%0d, Time=%0t",
                         expected, acc, $time);
                fail_count = fail_count + 1;
            end
            else begin
                $display("PASS: ACC=%0d, Time=%0t", acc, $time);
                pass_count = pass_count + 1;
            end
        end
    endtask

    // 5. Test sequence
    initial begin

        // Initialize signals
        rst = 1;
        en = 0;
        clear_acc = 0;
        a = 0;
        b = 0;

        expected_acc = 0;
        pass_count = 0;
        fail_count = 0;

        // TEST 1: Reset
        @(posedge clk);
        check_result(0);

        @(negedge clk);
        rst = 0;

        // TEST 2: Positive multiplication (3 * 4)
        a = 3;
        b = 4;
        en = 1;

        @(posedge clk);
        expected_acc = expected_acc + (a * b);
        check_result(expected_acc);

        // TEST 3: Negative multiplication (-3 * 4)
        @(negedge clk);
        a = -3;
        b = 4;

        @(posedge clk);
        expected_acc = expected_acc + (a * b);
        check_result(expected_acc);

        // TEST 4: Positive multiplication (5 * 2)
        @(negedge clk);
        a = 5;
        b = 2;

        @(posedge clk);
        expected_acc = expected_acc + (a * b);
        check_result(expected_acc);

        // TEST 5: Enable disabled (ACC should hold)
        @(negedge clk);
        en = 0;
        a = 10;
        b = 10;

        @(posedge clk);
        check_result(expected_acc);

        // TEST 6: Clear accumulator
        @(negedge clk);
        clear_acc = 1;

        @(posedge clk);
        expected_acc = 0;
        check_result(expected_acc);

        // Deassert clear
        @(negedge clk);
        clear_acc = 0;

        // TEST 7: Negative * Negative (-3 * -4)
        a = -3;
        b = -4;
        en = 1;

        @(posedge clk);
        expected_acc = expected_acc + (a * b);
        check_result(expected_acc);

        // TEST 8: Reset during operation
        @(negedge clk);
        rst = 1;

        @(posedge clk);
        expected_acc = 0;
        check_result(expected_acc);

        @(negedge clk);
        rst = 0;

        // Final report
        $display("--------------------------------");
        $display("SIMULATION SUMMARY");
        $display("Passed: %0d", pass_count);
        $display("Failed: %0d", fail_count);
        $display("--------------------------------");

        if (fail_count == 0)
            $display("ALL TESTS PASSED");
        else
            $display("SOME TESTS FAILED");

        $finish;
    end

    // 6. Waveform generation
    initial begin
        $dumpfile("mac_wave.vcd");
        $dumpvars(0, design_tb);
    end

endmodule
