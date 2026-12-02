`timescale 1ns/1ps
// Self-checking test of simd_add8 and baseline_add8.
// Exhaustive over all 2^17 (a,b,cin) for BOTH modes, plus named directed cases.
module tb;
    reg  [7:0] a, b; reg cin, mode;
    wire [7:0] sum;  wire cout_lo, cout;
    wire [7:0] bsum; wire bcout;
    integer errors = 0, tests = 0;
    integer i, m;
    reg [8:0] e8;  reg [4:0] e_lo, e_hi;

    simd_add8     dut  (.a(a), .b(b), .cin(cin), .simd_mode(mode),
                        .sum(sum), .cout_lo(cout_lo), .cout(cout));
    baseline_add8 base (.a(a), .b(b), .cin(cin), .sum(bsum), .cout(bcout));

    task check(input [255:0] name, input verbose);
    begin
        #5;
        tests = tests + 1;
        if (mode == 1'b0) begin
            e8 = a + b + cin;
            if ({cout, sum} !== e8 || {bcout, bsum} !== e8) begin
                errors = errors + 1;
                $display("FAIL [%0s] mode0 a=%h b=%h cin=%b got %b_%h exp %b_%h",
                         name, a, b, cin, cout, sum, e8[8], e8[7:0]);
            end else if (verbose)
                $display("PASS [%0s] mode0 a=%h b=%h cin=%b -> cout=%b sum=%h", name, a, b, cin, cout, sum);
        end else begin
            e_lo = a[3:0] + b[3:0] + cin;
            e_hi = a[7:4] + b[7:4];          // upper block carry-in forced to 0
            if ({cout_lo, sum[3:0]} !== e_lo || {cout, sum[7:4]} !== e_hi) begin
                errors = errors + 1;
                $display("FAIL [%0s] mode1 a=%h b=%h cin=%b got hi=%b_%h lo=%b_%h exp hi=%b_%h lo=%b_%h",
                         name, a, b, cin, cout, sum[7:4], cout_lo, sum[3:0],
                         e_hi[4], e_hi[3:0], e_lo[4], e_lo[3:0]);
            end else if (verbose)
                $display("PASS [%0s] mode1 a=%h b=%h cin=%b -> hi=%b_%h lo=%b_%h", name, a, b, cin, cout, sum[7:4], cout_lo, sum[3:0]);
        end
    end
    endtask

    initial begin
        $dumpfile("dump.vcd"); $dumpvars(0, tb);
        mode=0;
        a=8'h00; b=8'h00; cin=0; check("M0 zero", 1);
        a=8'hFF; b=8'hFF; cin=1; check("M0 max", 1);
        a=8'hFF; b=8'h00; cin=0; check("M0 propagate, no carry", 1);
        a=8'hFF; b=8'h00; cin=1; check("M0 worst-case carry", 1);
        a=8'h0F; b=8'h01; cin=0; check("M0 carry crosses nibble", 1);
        a=8'h80; b=8'h80; cin=0; check("M0 overflow", 1);
        a=8'hAA; b=8'h55; cin=0; check("M0 alternating", 1);
        a=8'hAA; b=8'h55; cin=1; check("M0 alternating + cin", 1);
        mode=1;
        a=8'h00; b=8'h00; cin=0; check("M1 zero", 1);
        a=8'hFF; b=8'hFF; cin=1; check("M1 max", 1);
        a=8'h0F; b=8'h01; cin=0; check("M1 lo carry NOT into hi", 1);
        a=8'hFF; b=8'h00; cin=1; check("M1 lo carry blocked", 1);
        a=8'h88; b=8'h88; cin=0; check("M1 both nibbles overflow", 1);
        a=8'hAA; b=8'h55; cin=1; check("M1 alternating + cin", 1);
        $dumpoff;   // exhaustive sweep not dumped (file would be huge)
        for (m = 0; m < 2; m = m + 1) begin
            mode = m[0];
            for (i = 0; i < 131072; i = i + 1) begin
                {a, b, cin} = i[16:0];
                check("exhaustive", 0);
            end
        end
        $display("----------------------------------------");
        $display("tb_simd_add8: %0d tests, %0d errors -> %0s", tests, errors, (errors==0) ? "PASS" : "FAIL");
        $finish;
    end
endmodule
