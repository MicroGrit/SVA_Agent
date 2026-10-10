module rv_fifo_demo #(
    parameter int DATA_W = 8,
    parameter int DEPTH = 4,
    parameter bit BUG_VALID_DROP = 1'b0,
    parameter bit BUG_DATA_CHANGE = 1'b0,
    parameter bit BUG_OVERFLOW = 1'b0,
    parameter bit BUG_UNDERFLOW = 1'b0
) (
    input  logic clk,
    input  logic rst_n,
    input  logic s_valid,
    output logic s_ready,
    input  logic [DATA_W-1:0] s_data,
    output logic m_valid,
    input  logic m_ready,
    output logic [DATA_W-1:0] m_data
);
    localparam int PTR_W = (DEPTH <= 2) ? 1 : $clog2(DEPTH);
    localparam int COUNT_W = $clog2(DEPTH + 1);

    logic [DATA_W-1:0] mem [0:DEPTH-1];
    logic [PTR_W-1:0] wr_ptr;
    logic [PTR_W-1:0] rd_ptr;
    logic [COUNT_W-1:0] count;
    logic full;
    logic empty;
    logic push;
    logic pop;
    logic forced_drop;
    logic data_corrupt_toggle;

    assign full  = (count == DEPTH[COUNT_W-1:0]);
    assign empty = (count == '0);

    assign s_ready = BUG_OVERFLOW ? 1'b1 : !full;
    assign m_valid = BUG_UNDERFLOW ? 1'b1 : ((!empty) && !(BUG_VALID_DROP && forced_drop));
    assign m_data  = (BUG_DATA_CHANGE && data_corrupt_toggle) ?
                     (mem[rd_ptr] ^ {{(DATA_W-1){1'b0}}, 1'b1}) : mem[rd_ptr];

    assign push = s_valid && s_ready;
    assign pop  = m_valid && m_ready;

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            wr_ptr     <= '0;
            rd_ptr     <= '0;
            count      <= '0;
            forced_drop <= 1'b0;
            data_corrupt_toggle <= 1'b0;
        end else begin
            if (BUG_DATA_CHANGE && m_valid && !m_ready)
                data_corrupt_toggle <= ~data_corrupt_toggle;
            else
                data_corrupt_toggle <= 1'b0;

            if (BUG_VALID_DROP) begin
                if (m_valid && !m_ready)
                    forced_drop <= 1'b1;
                else if (m_ready)
                    forced_drop <= 1'b0;
            data_corrupt_toggle <= 1'b0;
            end

            if (push) begin
                mem[wr_ptr] <= s_data;
                if (wr_ptr == DEPTH-1)
                    wr_ptr <= '0;
                else
                    wr_ptr <= wr_ptr + 1'b1;
            end

            if (pop) begin
                if (rd_ptr == DEPTH-1)
                    rd_ptr <= '0;
                else
                    rd_ptr <= rd_ptr + 1'b1;
            end

            case ({push, pop})
                2'b10: if (count < DEPTH[COUNT_W-1:0]) count <= count + 1'b1;
                2'b01: if (count != '0) count <= count - 1'b1;
                default: count <= count;
            endcase
        end
    end
endmodule
