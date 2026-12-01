module accelerator_controller (
    input  logic clk,
    input  logic rst,

    // External control
    input  logic start,
    input  logic load_valid,

    // Status
    output logic busy,
    output logic done,

    // Input buffer control
    output logic input_write_en,

    // Systolic array control
    output logic array_en,
    output logic array_clear,
    output logic [3:0] compute_cycle,

    // Output buffer control
    output logic result_write_en,
    output logic [3:0] result_addr
);

    // FSM states
    typedef enum logic [2:0] {
        IDLE,
        LOAD,
        CLEAR,
        COMPUTE,
        STORE,
        DONE
    } state_t;

    state_t state;

    logic [4:0] load_count;
    logic [3:0] compute_count;
    logic [4:0] store_count;

    // Sequential FSM
    always_ff @(posedge clk) begin

        if (rst) begin
            state         <= IDLE;
            load_count    <= 0;
            compute_count <= 0;
            store_count   <= 0;
        end

        else begin

            case (state)

                IDLE: begin
                    load_count    <= 0;
                    compute_count <= 0;
                    store_count   <= 0;

                    if (start)
                        state <= LOAD;
                end

                LOAD: begin
                    if (load_valid) begin
                        if (load_count == 15) begin
                            load_count <= 0;
                            state <= CLEAR;
                        end
                        else begin
                            load_count <= load_count + 1;
                        end
                    end
                end

                CLEAR: begin
                    compute_count <= 0;
                    state <= COMPUTE;
                end

                COMPUTE: begin
                    if (compute_count == 9) begin
                        compute_count <= 0;
                        store_count <= 0;
                        state <= STORE;
                    end
                    else begin
                        compute_count <= compute_count + 1;
                    end
                end

                STORE: begin
                    if (store_count == 15) begin
                        store_count <= 0;
                        state <= DONE;
                    end
                    else begin
                        store_count <= store_count + 1;
                    end
                end

                DONE: begin
                    state <= IDLE;
                end

                default: begin
                    state <= IDLE;
                end

            endcase
        end
    end

    // Combinational output logic
    always_comb begin

        busy            = 1'b0;
        done            = 1'b0;

        input_write_en  = 1'b0;

        array_en        = 1'b0;
        array_clear     = 1'b0;
        compute_cycle   = compute_count;

        result_write_en = 1'b0;
        result_addr     = store_count[3:0];

        case (state)

            IDLE: begin
                busy = 1'b0;
            end

            LOAD: begin
                busy = 1'b1;
                input_write_en = load_valid;
            end

            CLEAR: begin
                busy = 1'b1;
                array_clear = 1'b1;
            end

            COMPUTE: begin
                busy = 1'b1;
                array_en = 1'b1;
            end

            STORE: begin
                busy = 1'b1;
                result_write_en = 1'b1;
            end

            DONE: begin
                done = 1'b1;
            end

            default: begin
                busy = 1'b0;
            end

        endcase
    end

endmodule
