module fsm_demo #(
    parameter bit BUG_ILLEGAL_TRANSITION = 1'b0
) (
    input logic clk,
    input logic rst_n,
    input logic step,
    output logic [2:0] state
);
    localparam logic [2:0] ST_IDLE = 3'b001;
    localparam logic [2:0] ST_RUN  = 3'b010;
    localparam logic [2:0] ST_DONE = 3'b100;

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            state <= ST_IDLE;
        else if (step) begin
            case (state)
                ST_IDLE: state <= BUG_ILLEGAL_TRANSITION ? 3'b111 : ST_RUN;
                ST_RUN:  state <= ST_DONE;
                ST_DONE: state <= ST_IDLE;
                default: state <= ST_IDLE;
            endcase
        end
    end
endmodule
