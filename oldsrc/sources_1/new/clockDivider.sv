module clockDivider #(
    parameter int DIVIDER = 4
) (
    input logic clkIn,
    output logic clkOut
);

    int counter;

    always_ff @(posedge clkIn) begin
        counter <= counter + 1;
        if (counter >= DIVIDER - 1) begin
            counter <= 0;
        end
        clkOut <= (counter < DIVIDER/2) ? 1 : 0;
    end
endmodule