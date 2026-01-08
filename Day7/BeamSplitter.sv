module BeamSplitter #(
    parameter int width = 8
) (
    input logic clk,
    input logic rst,
    input logic valid,
    input logic [width-1:0] data,
    output logic [31:0] numBeams, // could use log(width) to optimize number of bits
                                // but that is overkill here
);
    logic initialized;
    logic [width-1:0] prevRow;
    logic [width-1:0] curRow;

    logic [31:0] beamSplits; // active beam splits (for the edge case that there was a beam splitter that was never activated)
    logic [31:0] totalBeamSplits;

    adderTree #(.width(width)) beam_adder (.in(prevRow & data), .out(beamSplits));
    assign numBeams = totalBeamSplits;

    always_ff @(posedge clk) begin
        if (rst) begin 
            prevRow <= '0;
            totalBeamSplits <= '0;
            initialized <= 0;
        end else if (valid) begin
            if (initialized) begin
                prevRow <= curRow;
                totalBeamSplits <= totalBeamSplits + beamSplits;
            end else begin
                prevRow <= data;
                initialized <= '1;
                totalBeamSplits <= totalBeamSplits;
            end

            outValid <= calcResult;

        end else begin
            totalBeamSplits <= totalBeamSplits;
            
        end
    end

    genvar i;
    generate
        for (i = 1; i < width - 1; i = i + 1)
            assign curRow[i] = ~data[i] & ((prevRow[i]) | (data[i-1] & prevRow[i-1]) | (data[i+1] & prevRow[i+1]));
    endgenerate

    assign curRow[0] = ~data[0] & (prevRow[0] | (data[1] & prevRow[1]));
    assign curRow[width-1] = ~data[width-1] & (prevRow[width-1] | (data[width-2] & prevRow[width-2]));

endmodule

module adderTree #(parameter width=8,
        parameter out_width = $clog2(width) + 1)
    (
        input logic [width-1:0] in,
        output logic [out_width-1:0] out
    );

    if (width == 1) begin
        assign out = in;
    end else begin
        localparam mid = width / 2;
        localparam left_width = width-mid;
        localparam right_width = mid;

        wire [$clog2(left_width):0] left;
        wire [$clog2(right_width):0] right;

        adderTree #(.width(left_width)) L (.in(in[width-1: mid]), .out(left));
        adderTree #(.width(right_width)) R (.in(in[mid-1:0]), .out(right));

        assign out = left + right;
    end
endmodule