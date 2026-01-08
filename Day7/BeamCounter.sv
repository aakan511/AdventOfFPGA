module BeamCounter #(
    parameter int width = 8
    // parameter int storageWidth = 64
) (
    input logic clk,
    input logic rst,
    input logic valid,
    input logic [width-1:0] data,
    output logic [63:0] numPaths // could use log(width) to optimize number of bits
                                 // but that is overkill here
);
    logic initialized;
    logic [width-1:0][63:0] prevRow;
    logic [width-1:0][63:0] curRow;

    adderTree #(.width(width)) beam_adder (.in(prevRow), .out(numPaths));

    always_ff @(posedge clk) begin
        if (rst) begin 
            prevRow <= '0;
            initialized <= 0;
        end else if (valid) begin
            if (initialized) begin
                prevRow <= curRow;
            end else begin
                // prevRow <= data; // INCORRECT
                for (integer i = 0; i < width; i=i+1) begin
                    if(data[i] == '1) prevRow[i] <= 1;
                    // else prevRow[i]
                end
                initialized <= '1;
            end

        end else begin

        end
    end

    genvar i;
    generate
        for (i = 1; i < width - 1; i = i + 1)
            assign curRow[i] = {64{~data[i]}} & (prevRow[i] + ({64{data[i-1]}} & prevRow[i-1]) + ({64{data[i+1]}} & prevRow[i+1]));
    endgenerate

    assign curRow[0] = {64{~data[0]}} & (prevRow[0] + (data[1] & prevRow[1]));
    assign curRow[width-1] ={64{~data[width-1]}} & (prevRow[width-1] + (data[width-2] & prevRow[width-2]));

endmodule

module adderTree #(parameter width=8)
    (
        input logic [width-1:0][63:0] in,
        output logic [63:0] out
    );

    if (width == 1) begin
        assign out = in[0];
    end else begin
        localparam mid = width / 2;
        localparam left_width = width-mid;
        localparam right_width = mid;

        wire [63:0] left;
        wire [63:0] right;

        adderTree #(.width(left_width)) L (.in(in[width-1: mid]), .out(left));
        adderTree #(.width(right_width)) R (.in(in[mid-1:0]), .out(right));

        assign out = left + right;
    end
endmodule