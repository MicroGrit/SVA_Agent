// FIFO checker binds to internal push/pop/full/empty/count signals of the demo DUT.
bind rv_fifo_demo sva_handshake_checker #(
    .DATA_W(DATA_W)
) u_sva_stream_output (
    .clk(clk), .rst_n(rst_n),
    .valid(m_valid), .ready(m_ready), .data(m_data),
    .req(1'b0), .ack(1'b0)
);

bind rv_fifo_demo sva_fifo_checker #(
    .DEPTH(DEPTH), .COUNT_W(COUNT_W)
) u_sva_fifo (
    .clk(clk), .rst_n(rst_n),
    .wr_en(push), .rd_en(pop), .full(full), .empty(empty), .count(count),
    .wr_ptr(wr_ptr), .rd_ptr(rd_ptr)
);

bind rv_fifo_demo sva_fifo_data_checker #(
    .DATA_W(DATA_W), .DEPTH(DEPTH), .PTR_W(PTR_W)
) u_sva_fifo_data (
    .clk(clk), .rst_n(rst_n), .wr_en(push), .rd_en(pop),
    .full(full), .empty(empty), .wr_data(s_data), .rd_data(m_data)
);

bind fsm_demo sva_fsm_checker #(
    .STATE_W(3), .ENCODING(1)
) u_sva_fsm (
    .clk(clk), .rst_n(rst_n), .state(state),
    .legal_state($onehot(state)), .transition_enable(step)
);

bind arb_demo sva_arb_checker #(
    .PORTS(2)
) u_sva_arb (
    .clk(clk), .rst_n(rst_n), .req(req), .grant(grant)
);

bind fsm_demo sva_fsm_transition_checker u_sva_fsm_transition (
    .clk(clk), .rst_n(rst_n), .step(step), .state(state)
);
