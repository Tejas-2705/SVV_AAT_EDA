//------------------------------------------------------------------------------
// File        : design.sv
// Author      : Tejas R S (1BM23EC280)
// Created     : <2026-02-07>
// Module      : dual_port_ram
// Project     : SystemVerilog and Verification (23EC6PE2SV),
//               Faculty: Prof. Ajaykumar Devarapalli
//
// Description : 
// Parameterized synchronous dual-port RAM.
//
// Port A:
//   - Write enable
//   - Address
//   - Write data
//
// Port B:
//   - Read address
//   - Registered read data output (1-cycle latency)
//
// Implemented using always_ff and memory array.
//------------------------------------------------------------------------------


module dual_port_ram #(
    parameter ADDR_WIDTH = 4,
    parameter DATA_WIDTH = 8
)(
    input  logic                   clk,

    // Port A - Write
    input  logic                   we_a,
    input  logic [ADDR_WIDTH-1:0]  addr_a,
    input  logic [DATA_WIDTH-1:0]  wdata_a,

    // Port B - Read
    input  logic [ADDR_WIDTH-1:0]  addr_b,
    output logic [DATA_WIDTH-1:0]  rdata_b
);

    logic [DATA_WIDTH-1:0] mem [0:(1<<ADDR_WIDTH)-1];

    always_ff @(posedge clk) begin
        if (we_a)
            mem[addr_a] <= wdata_a;

        rdata_b <= mem[addr_b];   // synchronous read
    end

endmodule
