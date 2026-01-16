`timescale 1ns/1ps
module skid_buffer #(
  parameter int width = 32
)(
  input  logic             clk,
  input  logic             reset,     // active-low as used in your always_ff
  input  logic             in_valid,
  input  logic [width-1:0] in_data,
  output logic [width-1:0] out_data,
  output logic             out_valid,
  output logic             in_ready,
  input  logic             out_ready
);
    
    logic [width-1:0] buf_data;
    logic full;
    logic in_fire;
    logic out_fire;
    
    always_comb
        begin
            out_valid =  full? 1'b1 :  in_valid;
            out_data = full? buf_data : in_data;

        end
    

    assign in_fire = in_ready & in_valid;
    assign out_fire = out_ready & out_valid;
    assign in_ready = !full || out_ready;

    

    always@(posedge clk or negedge reset) begin
        if(!reset) begin
            full <= 1'b0;             
            buf_data <= 1'b0;             
            end
        else begin
            if (full) begin
                if(out_fire & !in_fire) begin // capture data
                    full <= 0;
                    buf_data <= 0;
                end
                else if(out_fire & in_fire) begin // pass through
                    buf_data <= in_data;
                    full <= 1;
                end
            end
            else begin
                if (in_fire & out_fire) begin
                    full <= 0;
                end
                else if(in_fire & !out_fire) begin //skid moment
                    buf_data <= in_data;
                    full <= 1;
                end
            end
        end
    end
endmodule      