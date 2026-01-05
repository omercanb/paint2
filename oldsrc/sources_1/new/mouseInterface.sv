`timescale 1ns / 1ps

module mouseInterface(
	input logic clk,
	input logic ps2Clk, ps2Data,
	output logic [8:0] x, y,
	output logic [2:0] btn
    );
	// logic [8:0] y;
    
    logic [1:0] byteCount;
    logic [3:0] bitCount;
    logic [8:0] xBuf, yBuf;
    logic [2:0] btnBuf;

    logic [10:0] shiftReg;


    logic ps2ClkNegEdge;
    logic [1:0] ps2ClkSync;
    logic ps2DataSync;

    assign ps2ClkNegEdge = (ps2ClkSync == 2'b10);

    always @(posedge clk) begin
        ps2ClkSync <= {ps2ClkSync[0], ps2Clk};
        ps2DataSync <= ps2Data;

        if (ps2ClkNegEdge) begin
            if (bitCount == 10) begin
                bitCount <= 0;
                if (byteCount == 2) begin
                    byteCount <= 0;
                    x <= xBuf;
                    y <= yBuf;
                    btn <= btnBuf;
                end else begin
                    byteCount <= byteCount + 1;
                end
                case (byteCount)
                    0: begin
                        btnBuf = shiftReg[9:7];
                        xBuf[8] = shiftReg[5];
                        yBuf[8] = shiftReg[4];
                    end
                    1: xBuf[7:0] = shiftReg[9:2];
                    2: yBuf[7:0] = shiftReg[9:2];
                endcase
            end else begin
                bitCount <= bitCount + 1;
            end
            shiftReg <= {shiftReg[9:0], ps2Data};
        end
    end
	 
endmodule