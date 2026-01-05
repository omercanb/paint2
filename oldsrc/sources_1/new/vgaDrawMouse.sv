module vgaDrawMouse(
    input logic clk,
    input logic reset,
    // input logic btnU, btnL, btnR, btnD, btnC,
    input logic [7:0] sw,
    input logic largeBrush,
    input logic ps2Clk, ps2Data,
    output logic hSync,
    output logic vSync,
    output logic [3:0] vgaRed, vgaBlue, vgaGreen
    );

    parameter [11:0] color1 = 12'h000; //black
    parameter [11:0] color2 = 12'hf00; //red
    parameter [11:0] color3 = 12'hf0a; //orange
    parameter [11:0] color4 = 12'hf0f; //yellow
    parameter [11:0] color5 = 12'h00a; //green
    parameter [11:0] color6 = 12'h0fa; //blue
    parameter [11:0] color7 = 12'hffa; //pink
    parameter [11:0] color8 = 12'hfff; //white

    parameter [9:0] screenX = 640;
    parameter [9:0] screenY = 480;

    // Color assignment
    logic [2:0] activeColor;
    logic [11:0] currColor;

    logic vgaClock;
    logic scrollClock;
    logic [3:0] red, blue, green;
    logic active;

    logic [9:0] x, y;
    logic [9:0] posX, posY;

    logic [18:0] readAddr;
    logic [18:0] writeAddr;
    logic [2:0] readData;
    logic [2:0] writeData;
    logic writeEnable;
    logic [18:0] screenAddr;
    logic [18:0] posAddr;
    assign screenAddr = y * screenX + x;
    assign posAddr = posY * screenX + posX;

    logic [8:0] mouseX, mouseY;
	logic [2:0] btn;

    mouseInterface mouse(
        .clk(clk),
        .ps2Clk(ps2Clk),
        .ps2Data(ps2Data),
        .x(mouseX),
        .y(mouseY),
        .btn(btn)
    );

    screenRam ram(
        .clk(clk),
        .writeAddress(writeAddr),
        .writeData(writeData),
        .writeEnable(writeEnable),
        .readAddress(readAddr),
        .readData(readData)
    );

    clockDivider # (
        .DIVIDER(1_000_000)
    ) scrollDivider (
        .clkIn(clk),
        .clkOut(scrollClock)
    );

    clockDivider # (
        .DIVIDER(4)
    ) divider (
        .clkIn(clk),
        .clkOut(vgaClock)
    );

    vgaDriver driver(
        .clk(vgaClock),
        .reset(0),
        .red(red), 
        .blue(blue), 
        .green(green),
        .x(x), 
        .y(y), 
        .active(active),
        .hSync(hSync),
        .vSync(vSync),
        .vgaRed(vgaRed), 
        .vgaBlue(vgaBlue), 
        .vgaGreen(vgaGreen),
        .cycleDone()
    );

    always_ff @(posedge clk) begin
        readAddr <= screenAddr;

        if (reset) begin
            writeEnable <= 1;
            writeData <= 12'hfff;
            writeAddr <= screenAddr;
        end else if (btn[2]) begin 
            writeEnable <= 1;
            if (!largeBrush) begin
                writeAddr <= posAddr;
                writeData <= activeColor; 
            end else begin
                if ((x - 1 <= posX && posX <= x + 1) &&
                    (y - 1 <= posY && posY <= y + 1)) begin
                    writeData <= activeColor;
                    writeAddr <= screenAddr;
                end
            end
        end else begin
            writeEnable <= 0;
        end

        if ((x - 3 <= posX && posX <= x + 3 && posX != x && posY == y) ||
            (y - 3 <= posY && posY <= y + 3 && posY != y && posX == x))
            {red, blue, green} <= 12'h777; // gray
        else
            {red, blue, green} <= currColor;

        if (sw[0]) activeColor <= 3'd0;
        else if (sw[1]) activeColor <= 3'd1;
        else if (sw[2]) activeColor <= 3'd2;
        else if (sw[3]) activeColor <= 3'd3;
        else if (sw[4]) activeColor <= 3'd4;
        else if (sw[5]) activeColor <= 3'd5;
        else if (sw[6]) activeColor <= 3'd6;
        else if (sw[7]) activeColor <= 3'd7;

        case (readData)
            3'b000: currColor <= color1;
            3'b001: currColor <= color2;
            3'b010: currColor <= color3;
            3'b011: currColor <= color4;
            3'b100: currColor <= color5;
            3'b101: currColor <= color6;
            3'b110: currColor <= color7;
            3'b111: currColor <= color8;
            default: currColor <= color1;
        endcase
    end

    always_ff @(posedge clk) begin
        if (reset) begin
            posX <= screenX/2;
            posY <= screenY/2;
        end 

    end
    always_ff @(posedge scrollClock) begin
        if (reset) begin
            posX <= screenX/2;
            posY <= screenY/2;
        end 
        if (mouseX[8] == 1) begin
            posX <= (posX > mouseX) ? posX - mouseX[7:0] : 0;
            posY <= (posY > mouseY) ? posY - mouseY[7:0] : 0;
        end else begin
            posX <= (posX + mouseX < screenX) ? posX + mouseX[7:0] : screenX - 1;
            posY <= (posY + mouseY < screenY) ? posY + mouseY[7:0] : screenY - 1;
        end
    end

endmodule
