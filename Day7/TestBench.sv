`timescale 1ns/1ns

module TestBench;
    // File I/O Variables
    integer file_handle;
    string file_name = "input.txt"; 
    string row_data;                   
    integer row_count = 0;
    integer calculationCycles = 0;

    parameter map_width = 141; // HAVE TO SET THIS MANUALLY
    bit[map_width-1:0] curRow;

    bit clk;
    bit rst;
    bit valid;

    logic [31:0] numSplits;
    logic [63:0] numPaths;

    BeamSplitter #(.width(map_width)) b0
    (
        .clk(clk),
        .rst(rst),
        .valid(valid),
        .data(curRow),
        .numSplits(numSplits)
    );
    BeamCounter #(.width(map_width)) b1
    (
        .clk(clk),
        .rst(rst),
        .valid(valid),
        .data(curRow),
        .numPaths(numPaths)
    );

    initial begin
        $dumpfile("trace.vcd");
        $dumpvars(0, TestBench);
        // Initializing DUT
        clk = '0;
        forever #1 clk <= ~clk;
    end

    always begin
        @(negedge clk)
        #1 
        rst <= '1;
        valid <= '0;

        @(negedge clk)
        #1
        rst <= '0;
        
        // Open the file
        file_handle = $fopen(file_name, "r");
        $display("--- Starting Map Parsing ---");

        while (!$feof(file_handle)) begin

            @(negedge clk)
            $fscanf(file_handle, "%s\n", row_data);
            // Trim the newline character
            if (row_data.len() > 0 && row_data[row_data.len()-1] == "\n") begin
                row_data = row_data.substr(0, row_data.len()-2); 
            end
            
            // if (row_data.len() == 0) continue; // Skip empty lines

            row_count++;
            
            // --- Character to Bit Conversion (Same logic as before) ---
            // curRow = 0; 
            // valid <= 0;
            for (int i = 0; i < row_data.len(); i++) begin
                if (row_data[i] != ".") begin
                    // Any non-dot character is 1'b1
                    curRow[i] <= 1'b1;
                end else begin
                    // '.' character is 1'b0
                    curRow[i] <= 1'b0;
                end
            end
            
            valid <= 1;

            // --- Test DUT with data ---
            $display("Row %0d (Length: %0d):", row_count, map_width);
            $display("  Original: %s", row_data);
            $display("  DUT Input: %b", curRow);
            
        end
        valid <= 0;
        curRow <= '0;
        @(posedge clk);
        $display("Beam processing sucessfull! Number of splits: %0d", numSplits);
        $display("Number of paths: %0d", numPaths);

        $fclose(file_handle);
        $display("Total valid rows processed: %0d", row_count);
        $finish;
    end
endmodule