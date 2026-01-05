`timescale 1ns / 1ps

module vgaDriverTb;

    logic clk;
    logic reset;
    logic [3:0] red, green, blue;
    logic hSync, vSync;
    logic [9:0] x, y;
    logic active;
    logic [3:0] vgaRed, vgaGreen, vgaBlue;

    vgaDriver uut (
        .clk(clk),
        .reset(reset),
        .red(red),
        .green(green),
        .blue(blue),
        .hSync(hSync),
        .vSync(vSync),
        .x(x),
        .y(y),
        .active(active),
        .vgaRed(vgaRed),
        .vgaBlue(vgaBlue),
        .vgaGreen(vgaGreen)
    );

    initial begin
        clk = 0;
        forever #5 clk = ~clk; 
    end

    initial begin
        reset = 1;
        #100
        reset = 0;
        
        red = 4'b0000;
        green = 4'b0000;
        blue = 4'b0000;

        #2000000000;
        $finish;
    end

    initial begin
        $monitor("Time: %0t | hSync: %b | vSync: %b | active: %b", $time, hSync, vSync, active);
    end
endmodule
