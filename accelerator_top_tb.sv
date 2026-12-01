// INT8 4x4 Systolic Array Accelerator Testbench
// Adds constrained-random stimulus and SystemVerilog functional coverage.

class matrix_operand_gen;
    rand bit signed [7:0] a;
    rand bit signed [7:0] b;

    // The variable types already limit values to signed INT8.
    // Distribution encourages sign and boundary corner cases.
    constraint operand_distribution {
        a dist {
            -128      := 2,
            127       := 2,
            0         := 2,
            [-127:-1] := 3,
            [1:126]   := 3
        };

        b dist {
            -128      := 2,
            127       := 2,
            0         := 2,
            [-127:-1] := 3,
            [1:126]   := 3
        };
    }
endclass


module accelerator_top_tb;

    logic clk;
    logic rst;
    logic start;
    logic load_valid;

    logic [3:0] load_index;
    logic signed [7:0] load_a, load_b;

    logic busy, done;
    logic [3:0][3:0][31:0] result;

    logic signed [7:0] A [0:3][0:3];
    logic signed [7:0] B [0:3][0:3];

    integer expected [0:3][0:3];

    integer total_errors;
    integer total_tests;
    integer total_comparisons;
    integer test_id;
    integer timeout_count;
    integer randomize_status;

    matrix_operand_gen gen;

    // Operand coverage: classify each actual multiply pair used by
    // the reference matrix-multiplication calculation.
    covergroup operand_cg with function sample(
        input logic signed [7:0] a_sample,
        input logic signed [7:0] b_sample
    );
        cp_a: coverpoint a_sample {
            bins a_negative = {[-127:-1]};
            bins a_zero     = {0};
            bins a_positive = {[1:126]};
            bins a_boundary = {-128, 127};
        }

        cp_b: coverpoint b_sample {
            bins b_negative = {[-127:-1]};
            bins b_zero     = {0};
            bins b_positive = {[1:126]};
            bins b_boundary = {-128, 127};
        }

        sign_cross: cross cp_a, cp_b;
    endgroup

    // Result coverage: classify each expected 32-bit matrix element.
    covergroup result_cg with function sample(input integer result_sample);
        cp_result: coverpoint result_sample {
            bins negative = {[-2147483647:-1]};
            bins zero     = {0};
            bins positive = {[1:2147483647]};
        }
    endgroup

    operand_cg operand_cov;
    result_cg  result_cov;

    accelerator_top dut (
        .clk(clk),
        .rst(rst),
        .start(start),
        .load_valid(load_valid),
        .load_index(load_index),
        .load_a(load_a),
        .load_b(load_b),
        .busy(busy),
        .done(done),
        .result(result)
    );

    // Clock generation
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // One complete accelerator test
    // mode 0 = constrained-random
    // mode 1-5 = directed tests

    task automatic run_matrix_test(
        input integer id,
        input integer mode
    );

        integer r, c, p;
        integer local_errors;

        begin
            // ---------------------------------
            // Generate or assign input matrices
            // ---------------------------------

            for (r = 0; r < 4; r++) begin
                for (c = 0; c < 4; c++) begin

                    case (mode)

                        // Test 1: Zero matrices
                        1: begin
                            A[r][c] = 0;
                            B[r][c] = 0;
                        end

                        // Test 2: Matrix multiplied by identity
                        2: begin
                            A[r][c] = (r * 4) + c + 1;

                            if (r == c)
                                B[r][c] = 1;
                            else
                                B[r][c] = 0;
                        end

                        // Test 3: All-negative operands
                        3: begin
                            A[r][c] = -2;
                            B[r][c] = -3;
                        end

                        // Test 4: INT8 boundary values
                        4: begin
                            case ((r + c) % 4)
                                0: A[r][c] = -128;
                                1: A[r][c] = 127;
                                2: A[r][c] = 0;
                                3: A[r][c] = 1;
                            endcase

                            case ((r + 2*c) % 4)
                                0: B[r][c] = -128;
                                1: B[r][c] = 127;
                                2: B[r][c] = 0;
                                3: B[r][c] = 1;
                            endcase
                        end

                        // Test 5: Mixed positive and negative operands
                        5: begin
                            if ((r + c) % 2 == 0)
                                A[r][c] = 3;
                            else
                                A[r][c] = -3;

                            if ((r + c) % 2 == 0)
                                B[r][c] = -2;
                            else
                                B[r][c] = 2;
                        end

                        // Constrained-random test
                        default: begin
                            randomize_status = gen.randomize();

                            if (randomize_status == 0)
                                $fatal(1, "Operand randomization failed in test %0d", id);

                            A[r][c] = gen.a;
                            B[r][c] = gen.b;
                        end

                    endcase
                end
            end

            // ---------------------------------
            // Reference model + functional coverage
            // ---------------------------------

            for (r = 0; r < 4; r++) begin
                for (c = 0; c < 4; c++) begin

                    expected[r][c] = 0;

                    for (p = 0; p < 4; p++) begin
                        // Sample the actual operand pair participating
                        // in each multiplication term A[r][p] * B[p][c].
                        operand_cov.sample(A[r][p], B[p][c]);

                        expected[r][c] =
                            expected[r][c] + A[r][p] * B[p][c];
                    end

                    // Sample each expected matrix result once.
                    result_cov.sample(expected[r][c]);
                end
            end

            // ---------------------------------
            // Start accelerator
            // ---------------------------------

            @(negedge clk);
            start = 1;

            @(negedge clk);
            start = 0;

            // Load matrices
            for (r = 0; r < 16; r++) begin
                @(negedge clk);

                load_valid = 1;
                load_index = r;

                load_a = A[r/4][r%4];
                load_b = B[r/4][r%4];
            end

            @(negedge clk);
            load_valid = 0;

            // ---------------------------------
            // Wait for completion
            // ---------------------------------

            timeout_count = 0;

            while (!done && timeout_count < 100) begin
                @(negedge clk);
                timeout_count++;
            end

            total_tests++;

            if (!done) begin
                $display("TEST %0d: TIMEOUT", id);
                total_errors++;
            end
            else begin
                local_errors = 0;

                // ---------------------------------
                // Scoreboard
                // ---------------------------------

                for (r = 0; r < 4; r++) begin
                    for (c = 0; c < 4; c++) begin

                        total_comparisons++;

                        if ($signed(result[r][c]) !== expected[r][c]) begin
                            $display(
                                "TEST %0d FAIL: C[%0d][%0d] DUT=%0d EXPECTED=%0d",
                                id, r, c,
                                $signed(result[r][c]),
                                expected[r][c]
                            );

                            local_errors++;
                        end
                    end
                end

                if (local_errors == 0)
                    $display("TEST %0d PASSED: 16/16 outputs matched", id);
                else
                    $display("TEST %0d FAILED: %0d mismatches",
                             id, local_errors);

                total_errors += local_errors;
            end

            // Allow controller to return to IDLE
            @(negedge clk);
        end
    endtask


    // ---------------------------------
    // Main regression
    // ---------------------------------

    initial begin
        $dumpfile("accelerator_regression.vcd");
        $dumpvars(0, accelerator_top_tb);

        // Construct class and covergroup objects.
        gen = new();
        operand_cov = new();
        result_cov = new();

        rst = 1;
        start = 0;
        load_valid = 0;
        load_index = 0;
        load_a = 0;
        load_b = 0;

        total_errors = 0;
        total_tests = 0;
        total_comparisons = 0;

        // Reproducible seed for the simulator's random streams.
        void'($urandom(32'h12345678));

        repeat (2) @(posedge clk);

        @(negedge clk);
        rst = 0;

        // ---------------------------------
        // Directed tests
        // ---------------------------------

        $display("\n==================================");
        $display("STARTING DIRECTED TESTS");
        $display("==================================");

        run_matrix_test(1, 1);
        run_matrix_test(2, 2);
        run_matrix_test(3, 3);
        run_matrix_test(4, 4);
        run_matrix_test(5, 5);

        // ---------------------------------
        // Constrained-random tests
        // ---------------------------------

        $display("\n==================================");
        $display("STARTING CONSTRAINED-RANDOM REGRESSION");
        $display("==================================");

        for (test_id = 6; test_id <= 25; test_id++) begin
            run_matrix_test(test_id, 0);
        end

        // ---------------------------------
        // Regression summary
        // ---------------------------------

        $display("\n==================================");
        $display("REGRESSION SUMMARY");
        $display("==================================");

        $display("Total tests       : %0d", total_tests);
        $display("Total comparisons : %0d", total_comparisons);
        $display("Total mismatches  : %0d", total_errors);

        if ((total_errors == 0) && (total_tests == 25))
            $display("REGRESSION PASSED");
        else
            $display("REGRESSION FAILED");

        // ---------------------------------
        // SystemVerilog functional coverage
        // ---------------------------------

        $display("\n==================================");
        $display("SYSTEMVERILOG FUNCTIONAL COVERAGE");
        $display("==================================");

        $display("Operand covergroup coverage : %0.2f%%",
                 operand_cov.get_coverage());

        $display("Operand cross coverage       : %0.2f%%",
                 operand_cov.sign_cross.get_inst_coverage());

        $display("Result covergroup coverage  : %0.2f%%",
                 result_cov.get_coverage());

        $display("==================================");

        $finish;
    end


    // =================================
    // SYSTEMVERILOG ASSERTIONS
    // =================================

    // 1. Reset must clear result registers
    property p_reset_clears_result;
        @(posedge clk)
        rst |=> (result == '0);
    endproperty

    assert property (p_reset_clears_result)
        else $error("Reset did not clear result");


    // 2. Array clear must clear PE accumulators
    property p_array_clear;
        @(posedge clk)
        dut.array_clear |=> (dut.c_out == '0);
    endproperty

    assert property (p_array_clear)
        else $error("Array accumulators not cleared");


    // 3. Accumulators must hold when array is disabled
    property p_array_hold;
        @(posedge clk)
        (!rst && !dut.array_en && !dut.array_clear)
        |=> $stable(dut.c_out);
    endproperty

    assert property (p_array_hold)
        else $error("Accumulator changed while disabled");

endmodule
