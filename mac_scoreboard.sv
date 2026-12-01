module mac_scoreboard (
    input logic clk,
    input logic rst,
    input logic en,
    input logic clear_acc,
    input logic signed [7:0] a,
    input logic signed [7:0] b,
    input logic signed [31:0] acc
);

    logic signed [31:0] expected_acc;
    integer pass_count;
    integer fail_count;

    initial begin
        expected_acc = 0;
        pass_count = 0;
        fail_count = 0;
    end

    always @(posedge clk) begin

        // Wait for DUT's nonblocking assignment to complete
        #1;

        if (rst)
            expected_acc = 0;

        else if (clear_acc)
            expected_acc = 0;

        else if (en)
            expected_acc = expected_acc + (a * b);

        // Compare reference model against DUT
        if (acc !== expected_acc) begin
            $display(
                "SCOREBOARD FAIL: Expected=%0d Actual=%0d Time=%0t",
                expected_acc, acc, $time
            );
            fail_count = fail_count + 1;
        end
        else begin
            $display(
                "SCOREBOARD PASS: Expected=%0d Actual=%0d",
                expected_acc, acc
            );
            pass_count = pass_count + 1;
        end

    end

endmodule
