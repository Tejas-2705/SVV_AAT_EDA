//------------------------------------------------------------------------------
// File        : design.sv
// Author      : Tejas R S (1BM23EC280)
// Created     : <2026-02-02>
// Module      : alu
// Project     : SystemVerilog and Verification (23EC6PE2SV),
//               Faculty: Prof. Ajaykumar Devarapalli
//
// Description : 
// RTL implementation of an 8-bit Arithmetic Logic Unit (ALU).
// The module supports four operations selected via opcode:
//
//   00 - ADD
//   01 - SUB
//   10 - MUL
//   11 - XOR
//
// The design is purely combinational and produces a 16-bit result
// to accommodate multiplication overflow.
//------------------------------------------------------------------------------

module alu (
    input  logic [7:0] a,
    input  logic [7:0] b,
    input  logic [1:0] opcode,
    output logic [15:0] result
);

    always_comb begin
        case(opcode)
            2'b00: result = a + b;   // ADD
            2'b01: result = a - b;   // SUB
            2'b10: result = a * b;   // MUL
            2'b11: result = a ^ b;   // XOR
            default: result = 0;
        endcase
    end

endmodule