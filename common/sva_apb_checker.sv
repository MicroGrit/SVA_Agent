module sva_apb_checker #(
    parameter int ADDR_W = 32,
    parameter int DATA_W = 32
) (
    input logic clk,
    input logic rst_n,
    input logic psel,
    input logic penable,
    input logic pready,
    input logic pwrite,
    input logic [ADDR_W-1:0] paddr,
    input logic [DATA_W-1:0] pwdata
);
    // APB setup phase must be followed by access phase.
    a_setup_to_access: assert property (@(posedge clk) disable iff (!rst_n)
        (psel && !penable) |=> (psel && penable));

    // During wait states, control/address/write data remain stable.
    a_wait_control_stable: assert property (@(posedge clk) disable iff (!rst_n)
        (psel && penable && !pready) |=>
        (psel && penable && $stable({pwrite, paddr, pwdata}));

    c_apb_transfer: cover property (@(posedge clk) disable iff (!rst_n)
        psel && penable && pready);
endmodule
