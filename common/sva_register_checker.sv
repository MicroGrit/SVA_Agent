module sva_register_checker #(
    parameter int ADDR_W = 8,
    parameter int DATA_W = 32,
    parameter logic [ADDR_W-1:0] THIS_ADDR = '0,
    parameter logic [DATA_W-1:0] RESET_VALUE = '0,
    parameter logic [DATA_W-1:0] RESERVED_MASK = '0,
    parameter logic [ADDR_W-1:0] ADDR_MIN = '0,
    parameter logic [ADDR_W-1:0] ADDR_MAX = {ADDR_W{1'b1}},
    parameter bit READ_ONLY = 1'b0,
    parameter bit CHECK_ADDR_RANGE = 1'b0
) (
    input logic clk,
    input logic rst_n,
    input logic wr_en,
    input logic [ADDR_W-1:0] wr_addr,
    input logic [DATA_W-1:0] wr_data,
    input logic rd_en,
    input logic [ADDR_W-1:0] rd_addr,
    input logic [DATA_W-1:0] rd_data,
    input logic [DATA_W-1:0] reg_value
);
    a_register_reset_value: assert property (@(posedge clk)
        !rst_n |-> (reg_value == RESET_VALUE));

    a_reserved_bits_zero: assert property (@(posedge clk) disable iff (!rst_n)
        (reg_value & RESERVED_MASK) == '0);

    generate
        if (CHECK_ADDR_RANGE) begin : g_addr_range
            a_write_address_in_range: assert property (@(posedge clk) disable iff (!rst_n)
                wr_en |-> ((wr_addr >= ADDR_MIN) && (wr_addr <= ADDR_MAX)));
            a_read_address_in_range: assert property (@(posedge clk) disable iff (!rst_n)
                rd_en |-> ((rd_addr >= ADDR_MIN) && (rd_addr <= ADDR_MAX)));
        end
    endgenerate

    a_read_data_matches_register: assert property (@(posedge clk) disable iff (!rst_n)
        (rd_en && (rd_addr == THIS_ADDR)) |-> (rd_data == reg_value));

    generate
        if (READ_ONLY) begin : g_ro
            a_ro_ignores_write: assert property (@(posedge clk) disable iff (!rst_n)
                (wr_en && (wr_addr == THIS_ADDR)) |=> $stable(reg_value));
        end else begin : g_rw
            a_rw_write_updates_value: assert property (@(posedge clk) disable iff (!rst_n)
                (wr_en && (wr_addr == THIS_ADDR)) |=> (reg_value == $past(wr_data)));
        end
    endgenerate
endmodule
