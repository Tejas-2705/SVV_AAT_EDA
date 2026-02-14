//------------------------------------------------------------------------------
// File        : testbench.sv
// Author      : Tejas R S (1BM23EC280)
// Created     : <2026-02-04>
// Module      : tb
// Project     : SystemVerilog and Verification (23EC6PE2SV),
//               Faculty: Prof. Ajaykumar Devarapalli
//
// Description : 
// Assertion-based verification environment for ATM FSM.
//
// Features:
//  - Functional coverage of all FSM states
//  - Transition coverage between states
//  - SystemVerilog assertions:
//      * Cash dispensed only if PIN and balance are valid
//      * FSM returns to IDLE after DISPENSE
//  - Directed test scenarios covering:
//      * Incorrect PIN
//      * Insufficient balance
//      * Successful withdrawal
//
// Goal: Achieve full state and transition coverage.
//------------------------------------------------------------------------------


`timescale 1ns/1ps

module tb;

    logic clk;
    logic rst;
    logic card_inserted;
    logic pin_correct;
    logic balance_ok;
    logic dispense_cash;

    atm_controller dut (
        .clk(clk),
        .rst(rst),
        .card_inserted(card_inserted),
        .pin_correct(pin_correct),
        .balance_ok(balance_ok),
        .dispense_cash(dispense_cash)
    );

    // Clock
    always #5 clk = ~clk;

    //============================================
    // COVERAGE
    //============================================
    covergroup atm_cg @(posedge clk);

        // State coverage
        coverpoint dut.state;

        // Transition coverage
        coverpoint dut.state {
            bins idle_to_pin   = (0 => 1);
            bins pin_to_bal    = (1 => 2);
            bins bal_to_disp   = (2 => 3);
            bins disp_to_idle  = (3 => 0);
        }

    endgroup

    atm_cg cg;

    //============================================
    // ASSERTIONS
    //============================================

    // Cash only dispensed if both pin and balance were correct
    property dispense_condition;
        @(posedge clk)
        dispense_cash |-> (pin_correct && balance_ok);
    endproperty

    assert property (dispense_condition);

    // After dispense, must return to IDLE next cycle
    property return_to_idle;
        @(posedge clk)
        (dut.state == 3) |=> (dut.state == 0);
    endproperty

    assert property (return_to_idle);

    //============================================
    // Stimulus
    //============================================
    initial begin

        $dumpfile("dump.vcd");
        $dumpvars(0, tb);

        clk = 0;
        rst = 1;
        cg = new();

        #12 rst = 0;

        // Scenario 1: Wrong PIN
        card_inserted = 1; @(posedge clk);
        card_inserted = 0;
        pin_correct = 0; @(posedge clk);

        // Scenario 2: Correct PIN, insufficient balance
        card_inserted = 1; @(posedge clk);
        card_inserted = 0;
        pin_correct = 1; @(posedge clk);
        balance_ok = 0; @(posedge clk);

        // Scenario 3: Full successful withdrawal
        card_inserted = 1; @(posedge clk);
        card_inserted = 0;
        pin_correct = 1; @(posedge clk);
        balance_ok = 1; @(posedge clk);
        @(posedge clk);

        // Extra cycles
        repeat (5) @(posedge clk);

        $display("Final Coverage = %0.2f %%", cg.get_coverage());

        $finish;
    end

endmodule
