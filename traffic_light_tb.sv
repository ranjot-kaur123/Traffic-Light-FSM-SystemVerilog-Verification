// SystemVerilog testbench for the traffic light FSM.
// This is a lightweight monitor + scoreboard style testbench (not full UVM,
// but built using the same core idea): a monitor watches the DUT's output,
// and a scoreboard independently checks it against an expected model.

`timescale 1ns/1ps

module traffic_light_tb;

    typedef enum logic [1:0] {RED = 2'b00, GREEN = 2'b01, YELLOW = 2'b10} state_t;

    logic clk = 0;
    logic rst;
    logic [1:0] light;

    localparam int RED_TIME    = 10;
    localparam int GREEN_TIME  = 8;
    localparam int YELLOW_TIME = 3;

    traffic_light_fsm dut (
        .clk(clk), .rst(rst), .light(light)
    );

    always #5 clk = ~clk;

    int errors = 0;

    state_t expected_seq[6];
    int     expected_dur[6];

    int seq_idx = 0;
    state_t prev_state;
    time    last_change_time;
    int actual_cycles;
    int expected_cycles;
    state_t current_state;

    function automatic string state_to_str(state_t s);
        case (s)
            RED:    state_to_str = "RED";
            GREEN:  state_to_str = "GREEN";
            YELLOW: state_to_str = "YELLOW";
            default: state_to_str = "UNKNOWN";
        endcase
    endfunction

    initial begin
        $dumpfile("fsm_waveform.vcd");
        $dumpvars(0, traffic_light_tb);

        expected_seq[0] = GREEN;  expected_dur[0] = RED_TIME;
        expected_seq[1] = YELLOW; expected_dur[1] = GREEN_TIME;
        expected_seq[2] = RED;    expected_dur[2] = YELLOW_TIME;
        expected_seq[3] = GREEN;  expected_dur[3] = RED_TIME;
        expected_seq[4] = YELLOW; expected_dur[4] = GREEN_TIME;
        expected_seq[5] = RED;    expected_dur[5] = YELLOW_TIME;

        rst = 1;
        #12;
        rst = 0;

        prev_state       = RED;
        last_change_time = $time;

        forever begin
            @(posedge clk);
            current_state = state_t'(light);
            if (current_state !== prev_state) begin

                if (seq_idx < 6 && current_state !== expected_seq[seq_idx]) begin
                    errors++;
                    $display("FAIL [sequence]: expected %s, got %s at time %0t",
                              state_to_str(expected_seq[seq_idx]), state_to_str(current_state), $time);
                end else begin
                    $display("PASS [sequence]: transitioned to %s at time %0t",
                              state_to_str(current_state), $time);
                end

                actual_cycles = (($time - last_change_time) / 10);
                expected_cycles = expected_dur[seq_idx];
                if (actual_cycles !== expected_cycles) begin
                    errors++;
                    $display("FAIL [duration]: state lasted %0d cycles, expected %0d",
                              actual_cycles, expected_cycles);
                end else begin
                    $display("PASS [duration]: state lasted %0d cycles as expected",
                              actual_cycles);
                end

                last_change_time = $time;
                prev_state        = current_state;
                seq_idx++;
            end

            if (seq_idx >= 6) begin
                if (errors == 0)
                    $display("ALL FSM SEQUENCE AND TIMING TESTS PASSED");
                else
                    $display("%0d TESTS FAILED", errors);
                $finish;
            end
        end
    end

endmodule