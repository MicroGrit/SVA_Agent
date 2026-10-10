module sva_fifo_data_checker #(
    parameter int DATA_W = 8,
    parameter int DEPTH = 4,
    parameter int PTR_W = (DEPTH <= 2) ? 1 : $clog2(DEPTH)
) (
    input logic clk,
    input logic rst_n,
    input logic wr_en,
    input logic rd_en,
    input logic full,
    input logic empty,
    input logic [DATA_W-1:0] wr_data,
    input logic [DATA_W-1:0] rd_data
);
    // 独立shadow memory用于检查FIFO数据顺序/完整性。
    // 适用于无empty-bypass的同步FIFO；若读数据有寄存器延迟，请调整比较时序。
    logic [DATA_W-1:0] ref_mem [0:DEPTH-1];
    logic [PTR_W-1:0] ref_wr_ptr;
    logic [PTR_W-1:0] ref_rd_ptr;

    property p_read_data_matches_reference;
        @(posedge clk) disable iff (!rst_n)
            (rd_en && !empty) |-> (rd_data == ref_mem[ref_rd_ptr]);
    endproperty
    a_read_data_matches_reference: assert property (p_read_data_matches_reference);

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            ref_wr_ptr <= '0;
            ref_rd_ptr <= '0;
        end else begin
            if (wr_en && !full) begin
                ref_mem[ref_wr_ptr] <= wr_data;
                if (ref_wr_ptr == DEPTH-1)
                    ref_wr_ptr <= '0;
                else
                    ref_wr_ptr <= ref_wr_ptr + 1'b1;
            end
            if (rd_en && !empty) begin
                if (ref_rd_ptr == DEPTH-1)
                    ref_rd_ptr <= '0;
                else
                    ref_rd_ptr <= ref_rd_ptr + 1'b1;
            end
        end
    end
endmodule
