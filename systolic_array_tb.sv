module systolic_array_tb;

    parameter N = 4;

    logic clk;
    logic rst;
    logic en;
    logic clear_acc;

    // Packed arrays: must match systolic_array ports
    logic [N-1:0][7:0] a_in;
    logic [N-1:0][7:0] b_in;

    logic [N-1:0][N-1:0][31:0] c_out;

    // Input matrices
    logic signed [7:0] A [0:N-1][0:N-1];
    logic signed [7:0] B [0:N-1][0:N-1];

    // Expected output
    integer expected [0:N-1][0:N-1];

    integer i, j, t;
    integer errors;

    // DUT
    systolic_array #(.N(N)) dut (
        .clk(clk),
        .rst(rst),
        .en(en),
        .clear_acc(clear_acc),
        .a_in(a_in),
        .b_in(b_in),
        .c_out(c_out)
    );

    // Clock
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    initial begin

        $dumpfile("systolic_array.vcd");
        $dumpvars(0, systolic_array_tb);

        // Initialize
        rst = 1;
        en = 0;
        clear_acc = 0;

        a_in = '0;
        b_in = '0;

        // Matrix A
        A[0][0] = 1; A[0][1] = 2; A[0][2] = 3; A[0][3] = 4;
        A[1][0] = 2; A[1][1] = 0; A[1][2] = 1; A[1][3] = 3;
        A[2][0] = 1; A[2][1] = 1; A[2][2] = 1; A[2][3] = 1;
        A[3][0] = 3; A[3][1] = 2; A[3][2] = 1; A[3][3] = 0;

        // Matrix B
        B[0][0] = 1; B[0][1] = 0; B[0][2] = 2; B[0][3] = 1;
        B[1][0] = 0; B[1][1] = 1; B[1][2] = 1; B[1][3] = 2;
        B[2][0] = 2; B[2][1] = 1; B[2][2] = 0; B[2][3] = 1;
        B[3][0] = 1; B[3][1] = 2; B[3][2] = 1; B[3][3] = 0;

        // Expected C = A x B
        expected[0][0] = 11; expected[0][1] = 13;
        expected[0][2] = 8;  expected[0][3] = 8;

        expected[1][0] = 7;  expected[1][1] = 7;
        expected[1][2] = 7;  expected[1][3] = 3;

        expected[2][0] = 4;  expected[2][1] = 4;
        expected[2][2] = 4;  expected[2][3] = 4;

        expected[3][0] = 5;  expected[3][1] = 3;
        expected[3][2] = 8;  expected[3][3] = 8;

        // Reset for two clock cycles
        repeat (2) @(posedge clk);

        @(negedge clk);
        rst = 0;
        en = 1;

        $display("\nSTARTING 4x4 SYSTOLIC ARRAY TEST");
        $display("================================");

        // Feed skewed inputs
        // A[i][k] enters at cycle k+i
        // B[k][j] enters at cycle k+j
        //
        // Both operands meet at PE(i,j) at cycle k+i+j.

        for (t = 0; t < 10; t++) begin

            @(negedge clk);

            for (i = 0; i < N; i++) begin
                if ((t-i) >= 0 && (t-i) < N)
                    a_in[i] = A[i][t-i];
                else
                    a_in[i] = 0;
            end

            for (j = 0; j < N; j++) begin
                if ((t-j) >= 0 && (t-j) < N)
                    b_in[j] = B[t-j][j];
                else
                    b_in[j] = 0;
            end

            $display("\nCycle %0d", t);

            for (i = 0; i < N; i++)
                $write("A_in[%0d]=%0d  ", i, $signed(a_in[i]));

            $display("");

            for (j = 0; j < N; j++)
                $write("B_in[%0d]=%0d  ", j, $signed(b_in[j]));

            $display("");

            @(posedge clk);
            #1;

            $display("PE00 ACC = %0d", $signed(c_out[0][0]));
            $display("PE11 ACC = %0d", $signed(c_out[1][1]));
            $display("PE33 ACC = %0d", $signed(c_out[3][3]));

        end

        // Compare results
        errors = 0;

        $display("\n\nMATRIX MULTIPLICATION RESULTS");
        $display("==============================");

        for (i = 0; i < N; i++) begin
            for (j = 0; j < N; j++) begin

                $display(
                    "C[%0d][%0d] = %0d | Expected = %0d",
                    i, j,
                    $signed(c_out[i][j]),
                    expected[i][j]
                );

                if ($signed(c_out[i][j]) !== expected[i][j]) begin
                    $display("MISMATCH!");
                    errors = errors + 1;
                end
                else begin
                    $display("PASS");
                end

            end
        end

        $display("\n================================");

        if (errors == 0)
            $display("SUCCESS: ALL 16 OUTPUTS MATCH!");
        else
            $display("FAILED: %0d MISMATCHES", errors);

        $finish;

    end

endmodule