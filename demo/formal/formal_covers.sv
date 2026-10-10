module formal_covers (
    input logic clk,
    input logic rst_n,
    input logic s_valid,
    input logic s_ready,
    input logic m_valid,
    input logic m_ready,
    input logic full,
    input logic empty
);
    c_input_transfer: cover property (@(posedge clk) disable iff (!rst_n)
        s_valid && s_ready);
    c_output_transfer: cover property (@(posedge clk) disable iff (!rst_n)
        m_valid && m_ready);
    c_backpressure: cover property (@(posedge clk) disable iff (!rst_n)
        m_valid && !m_ready);
    c_full_reached: cover property (@(posedge clk) disable iff (!rst_n) full);
    c_empty_reached: cover property (@(posedge clk) disable iff (!rst_n) empty);
endmodule
