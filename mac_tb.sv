`timescale 1ns/1ps

import mac_pkg::*;

module mac_tb;

    logic clk;

    logic rst;
    logic en;
    logic clear_acc;

    logic signed [7:0] a, b;
    logic signed [31:0] acc;

    mac_transaction txn;

    // Clock generation
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // Driver
    mac_driver drv (
        .clk(clk),
        .rst(rst),
        .en(en),
        .clear_acc(clear_acc),
        .a(a),
        .b(b)
    );

    // DUT
    mac_unit dut (
        .clk(clk),
        .rst(rst),
        .en(en),
        .clear_acc(clear_acc),
        .a(a),
        .b(b),
        .acc(acc)
    );

    // Monitor
    mac_monitor mon (
        .clk(clk),
        .rst(rst),
        .en(en),
        .clear_acc(clear_acc),
        .a(a),
        .b(b),
        .acc(acc)
    );
    mac_assertions assertions (
    .clk(clk),
    .rst(rst),
    .en(en),
    .clear_acc(clear_acc),
    .acc(acc)
);
    // Scoreboard
    mac_scoreboard sb (
        .clk(clk),
        .rst(rst),
        .en(en),
        .clear_acc(clear_acc),
        .a(a),
        .b(b),
        .acc(acc)
    );

    // Test stimulus
    initial begin

        // Reset
        txn = '{rst:1, en:0, clear_acc:0, a:0, b:0};
        drv.drive_transaction(txn);

        // Positive multiplication: 3*4
        txn = '{rst:0, en:1, clear_acc:0, a:3, b:4};
        drv.drive_transaction(txn);

        // Negative multiplication: -3*4
        txn = '{rst:0, en:1, clear_acc:0, a:-3, b:4};
        drv.drive_transaction(txn);

        // Hold condition
        txn = '{rst:0, en:0, clear_acc:0, a:10, b:10};
        drv.drive_transaction(txn);

        // Clear has priority over enable
        txn = '{rst:0, en:1, clear_acc:1, a:10, b:20};
        drv.drive_transaction(txn);

        // Negative * negative
        txn = '{rst:0, en:1, clear_acc:0, a:-3, b:-4};
        drv.drive_transaction(txn);

        // Reset has highest priority
        txn = '{rst:1, en:1, clear_acc:1, a:10, b:10};
        drv.drive_transaction(txn);

        // Allow final scoreboard check to complete
        @(posedge clk);
        #2;

        $display("TEST COMPLETED");
        $finish;

    end

    // Waveform generation
    initial begin
        $dumpfile("mac_systemverilog.vcd");
        $dumpvars(0, mac_tb);
    end

endmodule
