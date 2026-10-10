module sva_arb_checker #(
    parameter int PORTS = 4,
    parameter bit CHECK_LSB_PRIORITY = 1'b0,
    parameter int MAX_GRANT_LAT = 0
) (
    input logic clk,
    input logic rst_n,
    input logic [PORTS-1:0] req,
    input logic [PORTS-1:0] grant
);
    a_grant_onehot0: assert property (@(posedge clk) disable iff (!rst_n)
        $onehot0(grant));

    a_grant_requires_request: assert property (@(posedge clk) disable iff (!rst_n)
        (grant & ~req) == '0);

    c_multiple_requests: cover property (@(posedge clk) disable iff (!rst_n)
        $countones(req) > 1);
    c_any_grant: cover property (@(posedge clk) disable iff (!rst_n)
        |grant);

    generate
        if (CHECK_LSB_PRIORITY) begin : g_priority
            for (genvar i = 0; i < PORTS; i++) begin : g_req
                if (i == 0) begin : g_first
                    a_highest_priority_granted: assert property (@(posedge clk) disable iff (!rst_n)
                        req[0] |-> grant[0]);
                end else begin : g_other
                    a_highest_active_request_granted: assert property (@(posedge clk) disable iff (!rst_n)
                        (req[i] && !(|req[i-1:0])) |-> grant[i]);
                end
            end
        end
        if (MAX_GRANT_LAT > 0) begin : g_fairness
            for (genvar j = 0; j < PORTS; j++) begin : g_port
                a_bounded_service: assert property (@(posedge clk) disable iff (!rst_n)
                    req[j] |-> ##[0:MAX_GRANT_LAT] grant[j]);
            end
        end
    endgenerate
endmodule
