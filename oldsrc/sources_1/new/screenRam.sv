module screenRam
    #(parameter DATA_WIDTH = 3,
      parameter ADDRESS_WIDTH = 19) (
  input logic clk,

  input logic [ADDRESS_WIDTH-1:0] writeAddress,
  input logic [DATA_WIDTH-1:0] writeData,
  input logic writeEnable,

  input logic [ADDRESS_WIDTH-1:0] readAddress,
  output logic [DATA_WIDTH-1:0] readData
);

  logic [DATA_WIDTH-1:0] memory [0:(1<<ADDRESS_WIDTH)-1];

  always_ff @ (posedge clk) begin
    if (writeEnable) begin
      memory[writeAddress] <= writeData;
    end
    readData <= memory[readAddress];
  end

endmodule
