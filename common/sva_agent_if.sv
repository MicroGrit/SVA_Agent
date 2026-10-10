interface sva_agent_if #(
    parameter int DATA_W = 32
) (
    input logic clk,
    input logic rst_n
);
    logic                  valid;
    logic                  ready;
    logic [DATA_W-1:0]     data;

    modport monitor (
        input clk, rst_n, valid, ready, data
    );

    modport source (
        input clk, rst_n, ready,
        output valid, data
    );

    modport sink (
        input clk, rst_n, valid, data,
        output ready
    );
endinterface
