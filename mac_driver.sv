import mac_pkg::*;
module mac_driver (
    input logic clk,

    output logic rst,
    output logic en,
    output logic clear_acc,
    output logic signed [7:0] a,
    output logic signed [7:0] b
);

    task drive_transaction(input mac_transaction txn);

        @(negedge clk);

        rst       = txn.rst;
        en        = txn.en;
        clear_acc = txn.clear_acc;
        a         = txn.a;
        b         = txn.b;

    endtask

endmodule