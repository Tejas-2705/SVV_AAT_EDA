//------------------------------------------------------------------------------
// File        : testbench.sv
// Author      : Tejas R S (1BM23EC280)
// Created     : <2026-02-07>
// Module      : tb
// Project     : SystemVerilog and Verification (23EC6PE2SV),
//               Faculty: Prof. Ajaykumar Devarapalli
//
// Description : 
// Self-checking verification testbench for dual-port RAM.
//
// Features:
//  - Deterministic write phase (all addresses covered)
//  - Read phase with synchronous latency handling
//  - Associative array reference model
//  - PASS/FAIL reporting
//  - Functional coverage:
//       * Address bins (0–15)
//       * Write enable bins
//       * Cross coverage (addr × we)
//
// Goal: Achieve 100% cross coverage and functional correctness.
//------------------------------------------------------------------------------

`timescale 1ns/1ps

module tb;

    parameter ADDR_WIDTH = 4;
    parameter DATA_WIDTH = 8;

    logic clk;
    logic we_a;
    logic [ADDR_WIDTH-1:0] addr_a;
    logic [DATA_WIDTH-1:0] wdata_a;

    logic [ADDR_WIDTH-1:0] addr_b;
    logic [DATA_WIDTH-1:0] rdata_b;

    dual_port_ram #(
        .ADDR_WIDTH(ADDR_WIDTH),
        .DATA_WIDTH(DATA_WIDTH)
    ) dut (
        .clk(clk),
        .we_a(we_a),
        .addr_a(addr_a),
        .wdata_a(wdata_a),
        .addr_b(addr_b),
        .rdata_b(rdata_b)
    );
    always #5 clk = ~clk;
    bit [DATA_WIDTH-1:0] ref_mem [0:15];
    covergroup ram_cg @(posedge clk);

        cp_addr: coverpoint addr_a {
            bins all_addr[] = {[0:15]};
        }

        cp_we: coverpoint we_a {
            bins write = {1};
            bins read  = {0};
        }

        cross cp_addr, cp_we;

    endgroup

    ram_cg cg;

    initial begin

        $dumpfile("dump.vcd");
        $dumpvars(0, tb);

        clk = 0;
        we_a = 0;
        addr_a = 0;
        addr_b = 0;
        wdata_a = 0;

        cg = new();

        #20;
        for (int i = 0; i < 16; i++) begin
            @(posedge clk);

            we_a   = 1;
            addr_a = i;
            wdata_a = $urandom_range(0,255);

            ref_mem[i] = wdata_a;

            cg.sample();
        end
        @(posedge clk);
        we_a = 0;
        for (int i = 0; i < 16; i++) begin

            @(posedge clk);
            addr_a = i;   // for cross coverage
            addr_b = i;

            @(posedge clk);   // latency cycle

            #1;   // avoid NBA race

            if (rdata_b === ref_mem[i])
                $display("PASS: Addr=%0d Data=%0d", i, rdata_b);
            else
                $display("FAIL: Addr=%0d Expected=%0d Got=%0d",
                         i, ref_mem[i], rdata_b);

            cg.sample();
        end

        $display("Final Coverage = %0.2f %%", cg.get_coverage());

        #20;
        $finish;
    end

endmodule
