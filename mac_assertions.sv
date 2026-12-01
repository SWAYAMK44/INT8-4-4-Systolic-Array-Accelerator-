module mac_assertions (
    input logic clk,
    input logic rst,
    input logic en,
    input logic clear_acc,
    input logic signed [31:0] acc
);

    // Assertion 1: Reset behavior
    property reset_check;
        @(posedge clk)
        rst |=> (acc == 0);
    endproperty

    assert property (reset_check)
        else $error("RESET ASSERTION FAILED");

    // Assertion 2: Clear behavior
    property clear_check;
        @(posedge clk)
        clear_acc |=> (acc == 0);
    endproperty

    assert property (clear_check)
        else $error("CLEAR ASSERTION FAILED");

    // Assertion 3: Hold behavior
    property hold_check;
        @(posedge clk)
        (!rst && !clear_acc && !en)
        |=> $stable(acc);
    endproperty

    assert property (hold_check)
        else $error("HOLD ASSERTION FAILED");

endmodule
