module arb_demo #(
    parameter bit BUG_MULTI_GRANT = 1'b0
) (
    input logic clk,
    input logic rst_n,
    input logic [1:0] req,
    output logic [1:0] grant
);
    always_comb begin
        if (BUG_MULTI_GRANT && (&req))
            grant = req;
        else if (req[0])
            grant = 2'b01;
        else if (req[1])
            grant = 2'b10;
        else
            grant = 2'b00;
    end
endmodule
