//------------------------------------------------------------------------------
// File        : design.sv
// Author      : Tejas R S (1BM23EC280)
// Created     : <2026-02-02>
// Module      : digital_clock
// Project     : SystemVerilog and Verification (23EC6PE2SV),
//               Faculty: Prof. Ajaykumar Devarapalli
//
// Description : 
// RTL implementation of a synchronous digital clock.
// The design maintains seconds (0–59) and minutes (0–59).
//
// - Seconds increment every clock cycle.
// - On 59 -> 0 rollover, minutes increment.
// - When minutes reach 59 and seconds roll over,
//   the clock resets to 00:00.
//
// Implemented using always_ff sequential logic.
//------------------------------------------------------------------------------


module digital_clock (
    input  logic clk,
    input  logic rst,
    output logic [5:0] sec,
    output logic [5:0] min
);

    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            sec <= 0;
            min <= 0;
        end
        else begin
            if (sec == 59) begin
                sec <= 0;
                if (min == 59)
                    min <= 0;
                else
                    min <= min + 1;
            end
            else begin
                sec <= sec + 1;
            end
        end
    end

endmodule
