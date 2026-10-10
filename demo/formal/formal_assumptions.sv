module formal_assumptions (
    input logic clk,
    input logic rst_n,
    input logic s_valid,
    input logic s_ready,
    input logic [7:0] s_data
);
    // 外部Source的Ready/Valid合法性约束：被DUT反压时，Source保持VALID/DATA。
    // 这是环境输入协议，不是对DUT输出行为的假设。
    // 本文件故意不内置reset sequence Assume：请在本机VC Formal中按真实
    // 时钟/复位规格配置reset，避免隐藏地强制某个复位周期数或造成过度约束。
    as_source_valid_stable: assume property (@(posedge clk) disable iff (!rst_n)
        (s_valid && !s_ready) |=> s_valid);

    as_source_data_stable: assume property (@(posedge clk) disable iff (!rst_n)
        (s_valid && !s_ready) |=> $stable(s_data));
endmodule
