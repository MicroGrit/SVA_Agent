module formal_assertions (
    input logic clk,
    input logic rst_n,
    input logic m_valid,
    input logic m_ready,
    input logic [7:0] m_data
);
    a_output_valid_stable: assert property (@(posedge clk) disable iff (!rst_n)
        (m_valid && !m_ready) |=> m_valid);

    a_output_data_stable: assert property (@(posedge clk) disable iff (!rst_n)
        (m_valid && !m_ready) |=> $stable(m_data));

    c_output_transfer: cover property (@(posedge clk) disable iff (!rst_n)
        m_valid && m_ready);

    c_output_backpressure: cover property (@(posedge clk) disable iff (!rst_n)
        m_valid && !m_ready ##1 m_valid && m_ready);
endmodule
