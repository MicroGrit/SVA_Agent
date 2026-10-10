module sva_data_checker #(
    parameter int DATA_W = 32,
    parameter logic [DATA_W-1:0] MIN_VALUE = '0,
    parameter logic [DATA_W-1:0] MAX_VALUE = {DATA_W{1'b1}},
    parameter bit CHECK_RANGE = 1'b0,
    parameter bit CHECK_STABLE_WHEN_INVALID = 1'b0
) (
    input logic clk,
    input logic rst_n,
    input logic valid,
    input logic [DATA_W-1:0] data
);
    generate
        if (CHECK_RANGE) begin : g_range
            a_data_in_range: assert property (@(posedge clk) disable iff (!rst_n)
                valid |-> ((data >= MIN_VALUE) && (data <= MAX_VALUE)));
        end
        if (CHECK_STABLE_WHEN_INVALID) begin : g_invalid_stable
            a_data_stable_when_invalid: assert property (@(posedge clk) disable iff (!rst_n)
                !valid |=> $stable(data));
        end
    endgenerate

`ifdef SVA_ENABLE_4STATE_X_CHECK
    // 仅用于四态仿真检查；不要默认认为它与二态Formal语义相同。
    a_no_unknown_data: assert property (@(posedge clk) disable iff (!rst_n)
        valid |-> !$isunknown(data));
`endif
endmodule
