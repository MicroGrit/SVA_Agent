module sva_handshake_checker #(
    parameter int DATA_W = 32,
    parameter int MAX_ACK_LAT = 0,
    parameter bit CHECK_REQ_ACK = 1'b0
) (
    input logic clk,
    input logic rst_n,
    input logic valid,
    input logic ready,
    input logic [DATA_W-1:0] data,
    input logic req,
    input logic ack
);
    // Ready/Valid：被反压时，VALID和DATA必须保持到握手完成。
    property p_valid_stable_under_backpressure;
        @(posedge clk) disable iff (!rst_n)
            (valid && !ready) |=> valid;
    endproperty
    a_valid_stable_under_backpressure: assert property (p_valid_stable_under_backpressure);

    property p_data_stable_under_backpressure;
        @(posedge clk) disable iff (!rst_n)
            (valid && !ready) |=> $stable(data);
    endproperty
    a_data_stable_under_backpressure: assert property (p_data_stable_under_backpressure);

    c_backpressure_seen: cover property (@(posedge clk) disable iff (!rst_n)
        valid && !ready);
    c_handshake_seen: cover property (@(posedge clk) disable iff (!rst_n)
        valid && ready);

    generate
        if (CHECK_REQ_ACK && (MAX_ACK_LAT > 0)) begin : g_req_ack
            property p_req_ack_bounded;
                @(posedge clk) disable iff (!rst_n)
                    req |-> ##[1:MAX_ACK_LAT] ack;
            endproperty
            a_req_ack_bounded: assert property (p_req_ack_bounded);
            c_req_ack: cover property (@(posedge clk) disable iff (!rst_n)
                req ##[1:MAX_ACK_LAT] ack);
        end
    endgenerate
endmodule
