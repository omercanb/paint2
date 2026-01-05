module vgaPattern(
    input logic clk,
    input logic reset,
    input logic btnU, btnL, btnR, btnD,
    // input logic [3:0] red, blue, green,
    // output logic [9:0] x, y, 
    // output logic active,
    output logic hSync,
    output logic vSync,
    output logic [3:0] vgaRed, vgaBlue, vgaGreen
    );

    logic [3:0] red, blue, green;
    logic [9:0] x, y;
    logic active;

    logic vgaClock;
    logic scrollClock;

    logic [11:0] color1, color2;
    assign color1 = 12'h005;
    assign color2 = 12'hf00;

    logic [9:0] xOffset, yOffset;
    logic [1:0] direction;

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
        .reset(reset),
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
        .vgaGreen(vgaGreen)
    );


    always_ff @(posedge clk) begin
        if (btnR) direction = 2'b00;
        else if (btnU) direction = 2'b01;
        else if (btnL) direction = 2'b10;
        else if (btnD) direction = 2'b11;
        else direction = direction;
    end

    always_ff @(posedge scrollClock) begin
        case (direction)
            2'b00: begin 
                if (xOffset == 0) 
                    xOffset <= 199;
                else
                    xOffset <= xOffset - 1;
            end
            2'b01: begin 
                if (yOffset == 199) 
                    yOffset <= 0;
                else
                    yOffset <= yOffset + 1;
            end
            2'b10: begin 
                if (xOffset == 199) 
                    xOffset <= 0;
                else
                    xOffset <= xOffset + 1;
            end
            2'b11: begin 
                if (yOffset == 0) 
                    yOffset <= 199;
                else
                    yOffset <= yOffset - 1;
            end
            default: xOffset <= xOffset;
        endcase
    end

    always_ff @(posedge clk) begin 
        if ((((x + xOffset) / 100) % 2) + (((y + yOffset) / 100) % 2) % 2 == 1) begin
            red <= color1[11:8];
            blue <= color1[7:4];
            green <= color1[3:0];
        end else begin
            red <= color2[11:8];
            blue <= color2[7:4];
            green <= color2[3:0];
        end
    end
endmodule
