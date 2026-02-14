//------------------------------------------------------------------------------
// File        : testbench.sv
// Author      : Tejas R S (1BM23EC280)
// Created     : <2026-02-02>
// Module      : tb
// Project     : SystemVerilog and Verification (23EC6PE2SV),
//               Faculty: Prof. Ajaykumar Devarapalli
//
// Description : 
// Constrained-random verification environment for the ALU.
//
// Features:
//  - Enum-based opcode definition
//  - Transaction class with random inputs
//  - Distribution constraint ensuring MUL occurs >= 20%
//  - Functional coverage of all opcode values
//  - Automatic bin generation
//  - Waveform dumping for EPWave visualization
// Goal: Achieve 100% opcode functional coverage.
//------------------------------------------------------------------------------


`timescale 1ns/1ps
typedef enum logic [1:0] {
    ADD    = 2'b00,
    SUB    = 2'b01,
    MUL    = 2'b10,
    XOR_OP = 2'b11
} opcode_t;

class alu_transaction;

    rand bit [7:0] a;
    rand bit [7:0] b;
    rand opcode_t opcode;

    // Constraint: MUL at least 20%
    constraint mul_weight {
        opcode dist {
            ADD    := 30,
            SUB    := 30,
            MUL    := 20,
            XOR_OP := 20
        };
    }

    function void display();
        $display("A=%0d B=%0d OPCODE=%s",
                 a, b, opcode.name());
    endfunction

endclass

module tb;

    logic [7:0] a;
    logic [7:0] b;
    logic [1:0] opcode;
    logic [15:0] result;

    // DUT Instance
    alu dut (
        .a(a),
        .b(b),
        .opcode(opcode),
        .result(result)
    );

    alu_transaction trans;

    //==============================
    // Coverage
    //==============================
    covergroup alu_cg;
        coverpoint opcode;
    endgroup

    alu_cg cg;

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, tb);

        trans = new();
        cg = new();

        repeat (100) begin

            if (!trans.randomize())
                $fatal("Randomization failed!");

            // Drive inputs
            a = trans.a;
            b = trans.b;
            opcode = trans.opcode;

            #1;  // allow combinational logic

            // Display
            trans.display();
            $display("RESULT = %0d\n", result);

            // Sample coverage
            cg.sample();
        end

        $display("Final Coverage = %0.2f %%", cg.get_coverage());

        $finish;
    end

endmodule
