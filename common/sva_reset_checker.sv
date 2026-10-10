module sva_reset_checker #(
    parameter int WIDTH = 1,
    parameter logic [WIDTH-1:0] RESET_VALUE = '0,
    parameter bit CHECK_FIRST_CYCLE_AFTER_RELEASE = 1'b0
) (
    input logic clk,
    input logic rst_n,
    input logic [WIDTH-1:0] observed
);
    // 该属性在时钟沿采样复位期间的输出；异步复位的异步响应还需单独验证。
    property p_reset_value;
        @(posedge clk) (!rst_n) |-> (observed == RESET_VALUE);
    endproperty
    a_reset_value: assert property (p_reset_value);

    generate
        if (CHECK_FIRST_CYCLE_AFTER_RELEASE) begin : g_release_check
            property p_first_cycle_after_release;
                @(posedge clk) $rose(rst_n) |-> (observed == RESET_VALUE);
            endproperty
            a_first_cycle_after_release: assert property (p_first_cycle_after_release);
        end
    endgenerate
endmodule
