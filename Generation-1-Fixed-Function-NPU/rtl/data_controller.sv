`timescale 1ns / 1ps

module data_controller#(
    parameter int WIDTH = 8,
    parameter int ACC_W = 32,
    parameter int ROW = 2,
    parameter int COLUMN = 2
)(
    input logic clk,
    input logic rst_n,
    input logic valid_in,
    input logic signed [WIDTH-1:0] data_out_a [ROW*COLUMN],
    input logic signed [WIDTH-1:0] data_out_w [ROW*COLUMN],
    input logic signed [ACC_W-1:0] data_out_b [ROW*COLUMN],
    output logic signed [WIDTH-1:0] a [ROW*COLUMN],
    output logic signed [WIDTH-1:0] w [ROW],
    output logic signed [ACC_W-1:0] bi [ROW],
    output logic valid_out
);
    logic phase;
    
    logic signed [WIDTH-1:0] inter_array_a [ROW*COLUMN];
    logic signed [WIDTH-1:0] inter_array_w[ROW];
    logic signed [ACC_W-1:0] inter_array_bi[ROW];
    
    always_ff @(posedge clk) begin
        if (!rst_n) begin
            phase <= '0;
            valid_out <= '0;
            for (int i = 0; i < ROW*COLUMN; i++) begin
                inter_array_a[i] <= '0;
            end

            for (int i = 0; i < ROW; i++) begin
                inter_array_w[i] <= '0;
                inter_array_bi[i] <= '0;
            end
        end
        else begin
            valid_out <= '0;
            if (!phase) begin
                if (valid_in) begin
                    for (int i = 0; i < ROW*COLUMN; i++) begin
                        a[i] <= data_out_a[i];
                    end
                    
                    for (int j = 0; j < ROW; j++) begin
                        w[j] <= data_out_w[j];
                        bi[j] <= data_out_b[j];
                    end
                    
                    for (int k = 0; k < ROW; k++) begin
                        inter_array_w[k] <= data_out_w[k+2];
                        inter_array_bi[k] <= data_out_b[k+2];
                    end
                    
                    for (int i = 0; i < ROW*COLUMN; i++) begin
                        inter_array_a[i] <= data_out_a[i];
                    end
                    phase <= 1'b1;
                    valid_out <= 1'b1;
                end
            end
            else if (phase) begin
                for (int i = 0; i < ROW*COLUMN; i++) begin
                    a[i] <= inter_array_a[i];
                end
                for (int j = 0; j < ROW; j++) begin
                    w[j] <= inter_array_w[j];
                    bi[j] <= inter_array_bi[j];
                end
                phase <= 1'b0;
                valid_out <= 1'b1;
            end
        end    
    end
endmodule