//------------------------------------------------------------------------------
// File        : testbench.sv
// Author      : Tejas R S (1BM23EC280)
// Created     : <2026-02-05>
// Module      : tb
// Project     : SystemVerilog and Verification (23EC6PE2SV),
//               Faculty: Prof. Ajaykumar Devarapalli
//
// Description : 
// Constrained-random class-based verification example.
//
// Implements a class 'EthPacket' containing:
//   - Random variable 'len'
//   - Dynamic array 'payload[]'
//
// Constraints:
//   - 4 <= len <= 8
//   - payload.size() == len
//
// Functional coverage measures:
//   - All valid length values
//   - Matching payload sizes
//
// Demonstrates dynamic array constraints and coverage-driven closure.
//------------------------------------------------------------------------------


`timescale 1ns/1ps

module tb;

    // Signals for waveform visibility
    logic [3:0] len_sig;
    logic [3:0] size_sig;
    class EthPacket;

        rand int unsigned len;
        rand byte payload[];

        constraint len_range {
            len inside {[4:8]};
        }

        constraint size_match {
            payload.size() == len;
        }

    endclass

    EthPacket pkt;


    covergroup pkt_cg;

        cp_len: coverpoint len_sig {
            bins all_lengths[] = {[4:8]};
        }

        cp_size: coverpoint size_sig {
            bins all_sizes[] = {[4:8]};
        }

    endgroup

    pkt_cg cg;

    initial begin

        $dumpfile("dump.vcd");
        $dumpvars(0, tb);

        pkt = new();
        cg  = new();

        #1;

        // Force each length once (guarantees 100%)
        for (int l = 4; l <= 8; l++) begin

            if (!pkt.randomize() with { len == l; })
                $fatal("Randomization failed");

            // Mirror class values into signals
            len_sig  = pkt.len;
            size_sig = pkt.payload.size();

            $display("Time=%0t Len=%0d Size=%0d",
                      $time, len_sig, size_sig);

            cg.sample();

            #10;  // advance time for waveform
        end

        $display("Final Coverage = %0.2f %%", cg.get_coverage());

        #10;
        $finish;
    end

endmodule
