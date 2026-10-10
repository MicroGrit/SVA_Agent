module sva_fsm_transition_checker #(
    parameter logic [2:0] ST_IDLE = 3'b001,
    parameter logic [2:0] ST_RUN  = 3'b010,
    parameter logic [2:0] ST_DONE = 3'b100
) (
    input logic clk,
    input logic rst_n,
    input logic step,
    input logic [2:0] state
);
    a_idle_to_run: assert property (@(posedge clk) disable iff (!rst_n)
        (state == ST_IDLE && step) |=> (state == ST_RUN));
    a_run_to_done: assert property (@(posedge clk) disable iff (!rst_n)
        (state == ST_RUN && step) |=> (state == ST_DONE));
    a_done_to_idle: assert property (@(posedge clk) disable iff (!rst_n)
        (state == ST_DONE && step) |=> (state == ST_IDLE));
endmodule
