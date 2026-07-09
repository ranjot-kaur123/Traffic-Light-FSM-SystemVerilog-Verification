// Traffic Light Controller - a classic Finite State Machine (FSM)
// Cycles: RED -> GREEN -> YELLOW -> RED -> ... forever
// Each state holds for a different, configurable number of clock cycles.

module traffic_light_fsm (
    input        clk,
    input        rst,
    output reg [1:0] light   // 00 = RED, 01 = GREEN, 10 = YELLOW
);

    localparam RED    = 2'b00;
    localparam GREEN  = 2'b01;
    localparam YELLOW = 2'b10;

    localparam RED_TIME    = 10;
    localparam GREEN_TIME  = 8;
    localparam YELLOW_TIME = 3;

    reg [1:0] state;
    reg [7:0] counter;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            state   <= RED;
            counter <= 0;
        end else begin
            case (state)

                RED: begin
                    if (counter < RED_TIME - 1) begin
                        counter <= counter + 1;
                    end else begin
                        counter <= 0;
                        state   <= GREEN;
                    end
                end

                GREEN: begin
                    if (counter < GREEN_TIME - 1) begin
                        counter <= counter + 1;
                    end else begin
                        counter <= 0;
                        state   <= YELLOW;
                    end
                end

                YELLOW: begin
                    if (counter < YELLOW_TIME - 1) begin
                        counter <= counter + 1;
                    end else begin
                        counter <= 0;
                        state   <= RED;
                    end
                end

                default: state <= RED;

            endcase
        end
    end

    always @(*) begin
        light = state;
    end

endmodule