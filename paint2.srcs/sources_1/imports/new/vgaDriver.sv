`timescale 1ns / 1ps

module vgaDriver(
    input logic clk,
    input logic reset,
    input logic [3:0] red, blue, green,
    output logic [9:0] x, y, 
    output logic active,
    output logic hSync,
    output logic vSync,
    output logic [3:0] vgaRed, vgaBlue, vgaGreen,
    output logic cycleDone
    );

    typedef enum logic [1:0] {
        HACTIVE, HFRONT, HPULSE, HBACK
    } horizantalState;

    typedef enum logic [1:0] {
        VACTIVE, VFRONT, VPULSE, VBACK
    } verticalState;

    horizantalState hState;
    verticalState vState;

    assign x = hCount;
    assign y = vCount;

    logic [9:0] hCount, vCount;

    always_ff @(posedge clk) begin
        if ((hState == HACTIVE) & (vState == VACTIVE)) begin
            active <= 1;
        end else begin
            active <= 0;
        end
        
        if (reset) begin
            hState <= HACTIVE;
            vState <= VACTIVE;
            hCount <= 0;
            vCount <= 0;
            vSync <= 1;
            hSync <= 1;
            active <= 1;
        end else begin

            case (hState)
                HACTIVE: begin
                    if (hCount == 639) begin
                        hCount <= 0;
                        hState <= HFRONT;
                    end else
                        hCount <= hCount + 1;
                end
                HFRONT: begin
                    if (hCount == 15) begin
                        hCount <= 0;
                        hState <= HPULSE;
                        hSync <= 0;
                    end else
                        hCount <= hCount + 1;
                end
                HPULSE: begin
                    if (hCount == 95) begin
                        hCount <= 0;
                        hState <= HBACK;
                        hSync <= 1;
                    end else
                        hCount <= hCount + 1;
                end
                HBACK: begin
                    if (hCount == 47) begin
                        hCount <= 0;
                        hState <= HACTIVE;
                        vCount <= vCount + 1; // Increment vertical
                    end else
                        hCount <= hCount + 1;
                end
            endcase

            case(vState) 
                VACTIVE: begin
                    if (vCount == 479) begin
                        vCount <= 0;
                        vState <= VFRONT;
                    end
                    cycleDone <= 0;
                end
                VFRONT: begin
                    if (vCount == 9'd9) begin
                        vCount <= 0;
                        vState <= VPULSE;
                        vSync <= 0;
                    end
                end
                VPULSE: begin
                    if (vCount == 1) begin
                        vCount <= 0;
                        vState <= VBACK;
                        vSync <= 1;
                    end
                end
                VBACK: begin
                    if (vCount == 32) begin
                        vCount <= 0;
                        vState <= VACTIVE;
                        cycleDone <= 1;
                    end
                end
            endcase

            if (active) begin
                vgaRed <= red;
                vgaBlue <= blue;
                vgaGreen <= green;
            end else begin
                vgaRed <= 0;
                vgaBlue <= 0;
                vgaGreen <= 0;
            end

        end
    end



endmodule
