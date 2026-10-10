`timescale 1ns/1ps
module tb_demo;
    logic clk = 1'b0;
    logic rst_n = 1'b0;
    always #5 clk = ~clk;

    logic s_valid;
    logic [7:0] s_data;
    logic m_ready;
    logic [4:0] s_ready;
    logic [4:0] m_valid;
    logic [7:0] m_data [0:4];

    rv_fifo_demo #(.BUG_VALID_DROP(1'b0), .BUG_DATA_CHANGE(1'b0)) u_fifo_good (
        .clk(clk), .rst_n(rst_n), .s_valid(s_valid), .s_ready(s_ready[0]),
        .s_data(s_data), .m_valid(m_valid[0]), .m_ready(m_ready), .m_data(m_data[0])
    );
    rv_fifo_demo #(.BUG_VALID_DROP(1'b1)) u_fifo_bad_valid (
        .clk(clk), .rst_n(rst_n), .s_valid(s_valid), .s_ready(s_ready[1]),
        .s_data(s_data), .m_valid(m_valid[1]), .m_ready(m_ready), .m_data(m_data[1])
    );
    rv_fifo_demo #(.BUG_DATA_CHANGE(1'b1)) u_fifo_bad_data (
        .clk(clk), .rst_n(rst_n), .s_valid(s_valid), .s_ready(s_ready[2]),
        .s_data(s_data), .m_valid(m_valid[2]), .m_ready(m_ready), .m_data(m_data[2])
    );
    rv_fifo_demo #(.BUG_OVERFLOW(1'b1)) u_fifo_bad_overflow (
        .clk(clk), .rst_n(rst_n), .s_valid(s_valid), .s_ready(s_ready[3]),
        .s_data(s_data), .m_valid(m_valid[3]), .m_ready(m_ready), .m_data(m_data[3])
    );
    rv_fifo_demo #(.BUG_UNDERFLOW(1'b1)) u_fifo_bad_underflow (
        .clk(clk), .rst_n(rst_n), .s_valid(s_valid), .s_ready(s_ready[4]),
        .s_data(s_data), .m_valid(m_valid[4]), .m_ready(m_ready), .m_data(m_data[4])
    );

    logic step;
    logic [2:0] state_good, state_bad;
    fsm_demo u_fsm_good(.clk(clk), .rst_n(rst_n), .step(step), .state(state_good));
    fsm_demo #(.BUG_ILLEGAL_TRANSITION(1'b1)) u_fsm_bad(
        .clk(clk), .rst_n(rst_n), .step(step), .state(state_bad));

    logic [1:0] req;
    logic [1:0] grant_good, grant_bad;
    arb_demo u_arb_good(.clk(clk), .rst_n(rst_n), .req(req), .grant(grant_good));
    arb_demo #(.BUG_MULTI_GRANT(1'b1)) u_arb_bad(
        .clk(clk), .rst_n(rst_n), .req(req), .grant(grant_bad));

    task automatic tick(input int n);
        repeat (n) @(negedge clk);
    endtask

    initial begin
        s_valid = 1'b0;
        s_data = '0;
        m_ready = 1'b1;
        step = 1'b0;
        req = 2'b00;
        tick(3);
        rst_n = 1'b1;

        // 故意触发Underflow：BUG_UNDERFLOW实例在空FIFO时错误拉高M_VALID。
        m_ready = 1'b1;
        tick(2);

        // 填充FIFO，并在输出端制造Backpressure。
        m_ready = 1'b0;
        s_valid = 1'b1;
        s_data = 8'h11;
        tick(1);
        s_data = 8'h22;
        tick(1);
        s_data = 8'h33;
        tick(1);
        s_data = 8'h44;
        tick(1);

        // 第五笔写入：正常FIFO应反压；BUG_OVERFLOW实例错误接受。
        s_data = 8'h55;
        tick(2);
        s_valid = 1'b0;

        // 释放Backpressure，检查VALID/DATA保持错误。
        m_ready = 1'b1;
        tick(3);

        // FSM非法跳转和Arbiter多Grant。
        step = 1'b1;
        req = 2'b11;
        tick(1);
        step = 1'b0;
        req = 2'b00;
        tick(2);

        $display("SVA Agent demo stimulus completed. Assertion failures from BUG instances are expected.");
        $finish;
    end
endmodule
