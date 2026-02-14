//------------------------------------------------------------------------------
// File        : testbench.sv
// Author      : Tejas R S (1BM23EC280)
// Created     : <2026-02-02>
// Module      : tb
// Project     : SystemVerilog and Verification (23EC6PE2SV),
//               Faculty: Prof. Ajaykumar Devarapalli
//
// Description : 
// Functional verification testbench for the digital clock.
//
// Features:
//  - Clock and reset generation
//  - Functional coverage of all second values (0–59)
//  - Transition bin coverage for 59 => 0 rollover
//  - Coverage of minute increment behavior
//  - Long simulation to ensure full state space coverage
//
// Goal: Achieve 100% coverage including rollover transition.
//------------------------------------------------------------------------------


`timescale 1ns/1ps

module tb;

    logic clk;
    logic rst;
    logic [5:0] sec;
    logic [5:0] min;

    digital_clock dut (
        .clk(clk),
        .rst(rst),
        .sec(sec),
        .min(min)
    );

    always #5 clk = ~clk;

    covergroup clock_cg @(posedge clk);

        coverpoint sec {
            bins sec_values[] = {[0:59]};
            bins rollover = (59 => 0);
        }

        coverpoint min {
            bins min_values[] = {[0:59]};
        }

    endgroup

    clock_cg cg;

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, tb);

        clk = 0;
        rst = 1;
        cg = new();

        #12;
        rst = 0;

        // Run full 1 hour of clock cycles
        repeat (3700) begin
            @(posedge clk);
        end

        $display("Final Coverage = %0.2f %%", cg.get_coverage());

        $finish;
    end

endmodule
