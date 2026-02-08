`timescale 1ns/1ps

module tb_pipe_reg_valid_ready;

    parameter DATA_WIDTH = 32;

    logic clk;
    logic rst_n;

    logic in_valid;
    logic in_ready;
    logic [DATA_WIDTH-1:0] in_data;

    logic out_valid;
    logic out_ready;
    logic [DATA_WIDTH-1:0] out_data;

    // DUT instantiation
    pipe_reg_valid_ready #(
        .DATA_WIDTH(DATA_WIDTH)
    ) dut (
        .clk       (clk),
        .rst_n     (rst_n),
        .in_valid  (in_valid),
        .in_ready  (in_ready),
        .in_data   (in_data),
        .out_valid (out_valid),
        .out_ready (out_ready),
        .out_data  (out_data)
    );

    // Clock generation (10ns period)
    always #5 clk = ~clk;

    // Test sequence
    initial begin
        // Initialize
        clk       = 0;
        rst_n     = 0;
        in_valid  = 0;
        in_data   = 0;
        out_ready = 0;

        // Apply reset
        #20;
        rst_n = 1;
        $display("RESET RELEASED");

        // ----------------------------
        // Case 1: Normal transfer
        // ----------------------------
        @(posedge clk);
        in_valid  = 1;
        in_data   = 32'hA5A5_0001;
        out_ready = 1;

        wait (in_ready);
        @(posedge clk);
        in_valid = 0;

        $display("Sent data: %h", 32'hA5A5_0001);

        // ----------------------------
        // Case 2: Backpressure
        // ----------------------------
        @(posedge clk);
        in_valid  = 1;
        in_data   = 32'hDEAD_BEEF;
        out_ready = 0;   // apply backpressure

        @(posedge clk);
        in_valid = 0;

        #30;
        $display("Backpressure applied, data should be held");

        out_ready = 1;   // release backpressure
        @(posedge clk);

        // ----------------------------
        // Finish
        // ----------------------------
        #20;
        $display("TEST COMPLETED");
        $finish;
    end

    // Monitor
    always @(posedge clk) begin
        if (out_valid && out_ready) begin
            $display("Time=%0t | Output data consumed: %h",
                     $time, out_data);
        end
    end

endmodule
