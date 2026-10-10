module sva_fifo_checker #(
    parameter int DEPTH = 4,
    parameter int COUNT_W = $clog2(DEPTH + 1),
    parameter int PTR_W = (DEPTH <= 2) ? 1 : $clog2(DEPTH)
) (
    input logic clk,
    input logic rst_n,
    input logic wr_en,
    input logic rd_en,
    input logic full,
    input logic empty,
    input logic [COUNT_W-1:0] count,
    input logic [PTR_W-1:0] wr_ptr,
    input logic [PTR_W-1:0] rd_ptr
);
    // 默认FIFO契约：full时不接受写，empty时不接受读。
    // 若DUT允许full+pop同周期push或empty bypass，请按规格修改该契约。
    a_no_overflow: assert property (@(posedge clk) disable iff (!rst_n)
        !(wr_en && full));

    a_no_underflow: assert property (@(posedge clk) disable iff (!rst_n)
        !(rd_en && empty));

    a_count_in_range: assert property (@(posedge clk) disable iff (!rst_n)
        count <= DEPTH[COUNT_W-1:0]);

    a_full_matches_count: assert property (@(posedge clk) disable iff (!rst_n)
        full == (count == DEPTH[COUNT_W-1:0]));

    a_empty_matches_count: assert property (@(posedge clk) disable iff (!rst_n)
        empty == (count == '0));

    // 非 2 的幂次深度需要额外检查指针未进入未使用编码。
    a_wr_ptr_in_range: assert property (@(posedge clk) disable iff (!rst_n)
        wr_ptr < DEPTH);
    a_rd_ptr_in_range: assert property (@(posedge clk) disable iff (!rst_n)
        rd_ptr < DEPTH);

    c_fifo_full: cover property (@(posedge clk) disable iff (!rst_n) full);
    c_fifo_empty: cover property (@(posedge clk) disable iff (!rst_n) empty);
    c_fifo_simultaneous_rw: cover property (@(posedge clk) disable iff (!rst_n)
        wr_en && rd_en);
endmodule
