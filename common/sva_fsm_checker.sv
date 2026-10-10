module sva_fsm_checker #(
    parameter int STATE_W = 3,
    parameter int ENCODING = 1  // 0: binary/legal-only, 1: one-hot, 2: one-cold
) (
    input logic clk,
    input logic rst_n,
    input logic [STATE_W-1:0] state,
    input logic legal_state,
    input logic transition_enable
);
    a_state_legal: assert property (@(posedge clk) disable iff (!rst_n)
        legal_state);

    generate
        if (ENCODING == 1) begin : g_onehot
            a_state_onehot: assert property (@(posedge clk) disable iff (!rst_n)
                $onehot(state));
        end else if (ENCODING == 2) begin : g_onecold
            a_state_onecold: assert property (@(posedge clk) disable iff (!rst_n)
                $onehot(~state));
        end
    endgenerate

    // 若状态机没有使能，状态必须保持；合法转移表需在DUT专用checker中补充。
    a_state_hold_without_enable: assert property (@(posedge clk) disable iff (!rst_n)
        !transition_enable |=> $stable(state));
endmodule
