`timescale 1ns/1ps
// Exhaustive self-checking test of cla4: all 2^9 = 512 input combinations.
module tb;
    reg  [3:0] a, b; reg cin;
    wire [3:0] sum;  wire cout;
    integer errors = 0, tests = 0;
    integer i;
    reg [4:0] exp;

    cla4 dut (.a(a), .b(b), .cin(cin), .sum(sum), .cout(cout));

    task check(input [255:0] name);
    begin
        #5;
        exp = a + b + cin;      // reference model only (testbench, not RTL)
        tests = tests + 1;
        if ({cout, sum} !== exp) begin
            errors = errors + 1;
            $display("FAIL [%0s] a=%h b=%h cin=%b -> got %b_%h exp %b_%h",
                     name, a, b, cin, cout, sum, exp[4], exp[3:0]);
        end else
            $display("PASS [%0s] a=%h b=%h cin=%b -> cout=%b sum=%h", name, a, b, cin, cout, sum);
    end
    endtask

    initial begin
        $dumpfile("dump.vcd"); $dumpvars(0, tb);
        a=0;    b=0;    cin=0; check("zero");
        a=4'hF; b=4'hF; cin=1; check("max inputs");
        a=4'hF; b=0;    cin=0; check("a only / propagate, no carry");
        a=4'hF; b=0;    cin=1; check("full propagate, cin to cout (worst case)");
        a=0;    b=0;    cin=1; check("cin only");
        a=4'hF; b=4'h1; cin=0; check("generate at bit0 ripples up");
        a=4'h8; b=4'h8; cin=0; check("overflow, MSB generate");
        a=4'hA; b=4'h5; cin=0; check("alternating, all propagate");
        a=4'hA; b=4'h5; cin=1; check("alternating + cin");
        a=4'h5; b=4'h5; cin=0; check("alternating generate");
        $dumpoff;   // exhaustive sweep not dumped
        for (i = 0; i < 512; i = i + 1) begin
            {a, b, cin} = i[8:0];
            #5;
            exp = a + b + cin; tests = tests + 1;
            if ({cout, sum} !== exp) begin
                errors = errors + 1;
                $display("FAIL exhaustive a=%h b=%h cin=%b", a, b, cin);
            end
        end
        $display("----------------------------------------");
        $display("tb_cla4: %0d tests, %0d errors -> %0s", tests, errors, (errors==0) ? "PASS" : "FAIL");
        $finish;
    end
endmodule
