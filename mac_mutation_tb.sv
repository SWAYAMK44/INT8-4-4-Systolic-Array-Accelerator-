
module mac_mutation_tb;

    logic clk = 0;
    logic rst, en, clear_acc;
    logic signed [7:0] a, b;
    logic signed [31:0] acc;

    always #5 clk = ~clk;

    mac_unit dut (
        .clk(clk),
        .rst(rst),
        .en(en),
        .clear_acc(clear_acc),
        .a(a),
        .b(b),
        .acc(acc)
    );

    initial begin
        rst = 1;
        en = 0;
        clear_acc = 0;
        a = 0;
        b = 0;

        repeat (2) @(posedge clk);
        @(negedge clk);
        rst = 0;

        // First accumulate 3 * 4 = 12
        en = 1;
        a = 3;
        b = 4;

        @(posedge clk);
        #1;

        if (acc !== 12)
            $fatal("Initial accumulation failed");

        // Assert enable and clear simultaneously
        @(negedge clk);
        en = 1;
        clear_acc = 1;
        a = 2;
        b = 5;

        @(posedge clk);
        #1;

        // Clear must have priority over enable
        if (acc === 0)
            $display("PASS: Clear has priority over enable");
        else
            $fatal("FAIL: Expected 0, got %0d", acc);

        $finish;
    end

endmodule
