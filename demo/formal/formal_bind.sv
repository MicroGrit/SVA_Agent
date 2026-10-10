bind formal_top formal_assertions u_formal_assertions (
    .clk(clk), .rst_n(rst_n),
    .m_valid(u_dut.m_valid), .m_ready(m_ready), .m_data(u_dut.m_data)
);

bind formal_top formal_covers u_formal_covers (
    .clk(clk), .rst_n(rst_n),
    .s_valid(s_valid), .s_ready(u_dut.s_ready),
    .m_valid(u_dut.m_valid), .m_ready(m_ready),
    .full(u_dut.full), .empty(u_dut.empty)
);

bind formal_top sva_fifo_checker #(.DEPTH(4), .COUNT_W(3), .PTR_W(2)) u_formal_fifo_checker (
    .clk(clk), .rst_n(rst_n),
    .wr_en(u_dut.push), .rd_en(u_dut.pop),
    .full(u_dut.full), .empty(u_dut.empty), .count(u_dut.count),
    .wr_ptr(u_dut.wr_ptr), .rd_ptr(u_dut.rd_ptr)
);

bind formal_top sva_fifo_data_checker #(.DATA_W(8), .DEPTH(4), .PTR_W(2)) u_formal_fifo_data_checker (
    .clk(clk), .rst_n(rst_n),
    .wr_en(u_dut.push), .rd_en(u_dut.pop),
    .full(u_dut.full), .empty(u_dut.empty),
    .wr_data(s_data), .rd_data(u_dut.m_data)
);

bind formal_top sva_fsm_checker #(.STATE_W(3), .ENCODING(1)) u_formal_fsm_checker (
    .clk(clk), .rst_n(rst_n), .state(u_fsm.state),
    .legal_state($onehot(u_fsm.state)), .transition_enable(step)
);

bind formal_top sva_fsm_transition_checker u_formal_fsm_transition_checker (
    .clk(clk), .rst_n(rst_n), .step(step), .state(u_fsm.state)
);

bind formal_top sva_arb_checker #(.PORTS(2)) u_formal_arb_checker (
    .clk(clk), .rst_n(rst_n), .req(req), .grant(u_arb.grant)
);
