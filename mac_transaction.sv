package mac_pkg;

    typedef struct packed {
        logic rst;
        logic en;
        logic clear_acc;
        logic signed [7:0] a;
        logic signed [7:0] b;
    } mac_transaction;

endpackage