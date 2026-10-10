module formal_top #(
    parameter bit BUG_VALID_DROP = 1'b0,
    parameter bit BUG_DATA_CHANGE = 1'b0,
    parameter bit BUG_OVERFLOW = 1'b0,
    parameter bit BUG_UNDERFLOW = 1'b0,
    parameter bit BUG_ILLEGAL_TRANSITION = 1'b0,
    parameter bit BUG_MULTI_GRANT = 1'b0
) (
    input logic clk,
    input logic rst_n,
    input logic s_valid,
    input logic [7:0] s_data,
    input logic m_ready,
    input logic step,
    input logic [1:0] req
);
    logic s_ready;
    logic m_valid;
    logic [7:0] m_data;
    logic [2:0] state;
    logic [1:0] grant;

    rv_fifo_demo #(.DATA_W(8), .DEPTH(4),
        .BUG_VALID_DROP(BUG_VALID_DROP), .BUG_DATA_CHANGE(BUG_DATA_CHANGE),
        .BUG_OVERFLOW(BUG_OVERFLOW), .BUG_UNDERFLOW(BUG_UNDERFLOW)) u_dut (
        .clk(clk), .rst_n(rst_n),
        .s_valid(s_valid), .s_ready(s_ready), .s_data(s_data),
        .m_valid(m_valid), .m_ready(m_ready), .m_data(m_data)
    );

    fsm_demo #(.BUG_ILLEGAL_TRANSITION(BUG_ILLEGAL_TRANSITION)) u_fsm (
        .clk(clk), .rst_n(rst_n), .step(step), .state(state)
    );

    arb_demo #(.BUG_MULTI_GRANT(BUG_MULTI_GRANT)) u_arb (
        .clk(clk), .rst_n(rst_n), .req(req), .grant(grant)
    );

    formal_assumptions u_assumptions (
        .clk(clk), .rst_n(rst_n), .s_valid(s_valid), .s_ready(s_ready), .s_data(s_data)
    );
endmodule
