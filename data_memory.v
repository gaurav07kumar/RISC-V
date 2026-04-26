module data_mem_16kx8 (d_mem_address, d_mem_data_in, d_mem_en, d_mem_write_en, d_mem_clock, d_mem_rw_size, d_mem_out);
input [13:0] d_mem_address; //byte address for a read/write operation
input [31:0] d_mem_data_in; //data input for a write operation
input d_mem_en; //memory: active (1); idle (0)
input d_mem_write_en; // write (1); read (0)
input d_mem_clock; //clock
input [1:0] d_mem_rw_size; // read/write size: byte (00); half-word (01); word (10)
output [31:0] d_mem_out;     //data output from a read operation (irrespective of size)
reg [7:0] write_data_0; //write data for instance d_mem_byte_0 (MSB)
reg [7:0] write_data_1; //write data for instance d_mem_byte_1
reg [7:0] write_data_2; //write data for instance d_mem_byte_2
reg [7:0] write_data_3; //write data for instance d_mem_byte_3 (LSB)
reg [11:0] address_0; //byte address for instance d_mem_byte_0
 reg [11:0] address_1; //byte address for instance d_mem_byte_1
reg [11:0] address_2; //byte address for instance d_mem_byte_2
reg [11:0] address_3; //byte address for instance d_mem_byte_3
reg write_enable_0 ; //write enable input for instance d_mem_byte_0
reg write_enable_1 ; //write enable input for instance d_mem_byte_1
reg write_enable_2 ; //write enable input for instance d_mem_byte_2
reg write_enable_3 ; //write enable input for instance d_mem_byte_3
reg enable_0 ; // enable input for instance d_mem_byte_0
reg enable_1 ; //enable input for instance d_mem_byte_1
reg enable_2 ; //enable input for instance d_mem_byte_2
reg enable_3 ; //enable input for instance d_mem_byte_3
reg clock_0 ; // clock input for instance d_mem_byte_0
reg clock_1 ; //clock input for instance d_mem_byte_1
reg clock_2 ; //clock input for instance d_mem_byte_2
reg clock_3 ; //clock input for instance d_mem_byte_3

/* This module is to be  implemented by instantiating the 4k x 8bit single ported, synchronous read/write BRAM module four times using instance names: d_mem_byte_0, d_mem_byte_1, d_mem_byte_2, d_mem_byte_3. For each of these instances the required inputs are generated from the inputs to the top module - the logic for which is described below */
//Generation of write data input and write enable for the four instances of 4k x 8-bit BRAM
blk_mem_gen_0 d_mem_byte_0 (
  .clka(clock_0),    // input wire clka
  .ena(enable_0),      // input wire ena
  .wea(write_enable_0),      // input wire [0 : 0] wea
  .addra(address_0),  // input wire [11 : 0] addra
  .dina(write_data_0),    // input wire [7 : 0] dina
  .douta(d_mem_out[31:24])  // output wire [7 : 0] douta
);
blk_mem_gen_0 d_mem_byte_1 (
  .clka(clock_1),    // input wire clka
  .ena(enable_1),      // input wire ena
  .wea(write_enable_1),      // input wire [0 : 0] wea
  .addra(address_1),  // input wire [11 : 0] addra
  .dina(write_data_1),    // input wire [7 : 0] dina
  .douta(d_mem_out[23:16])  // output wire [7 : 0] douta
);
blk_mem_gen_0 d_mem_byte_2 (
  .clka(clock_2),    // input wire clka
  .ena(enable_2),      // input wire ena
  .wea(write_enable_2),      // input wire [0 : 0] wea
  .addra(address_2),  // input wire [11 : 0] addra
  .dina(write_data_2),    // input wire [7 : 0] dina
  .douta(d_mem_out[15:8])  // output wire [7 : 0] douta
);
blk_mem_gen_0 d_mem_byte_3 (
  .clka(clock_3),    // input wire clka
  .ena(enable_3),      // input wire ena
  .wea(write_enable_3),      // input wire [0 : 0] wea
  .addra(address_3),  // input wire [11 : 0] addra
  .dina(write_data_3),    // input wire [7 : 0] dina
  .douta(d_mem_out[7:0])  // output wire [7 : 0] douta
);
always @(*)
begin
//Generation of write data input and write enable for instance d_mem_byte_0:
casex ({d_mem_en, d_mem_write_en, d_mem_rw_size, d_mem_address [1:0]})
6 'b110000 : begin
write_data_0 = d_mem_data_in [7:0];
write_enable_0 = 1;
end
6 'b110100 : begin
write_data_0 = d_mem_data_in [15:8];
write_enable_0 = 1;
end
6 'b111000 : begin
write_data_0 = d_mem_data_in [31:24];
write_enable_0 = 1;
end
default :        begin
write_data_0 = 0;
write_enable_0 = 0;
end
endcase
//Generate enable signal en_0 for instance d_mem_byte_0
casex ({d_mem_en, d_mem_write_en, d_mem_rw_size, d_mem_address [1:0]})
6 'b1x0000 : enable_0 = 1;
6 'b1x0100 : enable_0 = 1;
6 'b1x1000 : enable_0 = 1;
default : enable_0 = 0;
endcase
//Generation of write data input and write enable for instance d_mem_byte_1:
casex ({d_mem_en, d_mem_write_en, d_mem_rw_size, d_mem_address [1:0]})
6 'b110001 : begin
write_data_1 = d_mem_data_in [7:0];
write_enable_1 = 1;
end
6 'b110100 : begin
write_data_1 = d_mem_data_in [7:0];
write_enable_1 = 1;
end
6 'b111000 : begin
write_data_1 = d_mem_data_in [23:16];
write_enable_1 = 1;
end
default :        begin
write_data_1 = 0;
write_enable_1 = 1;
end
endcase
casex ({d_mem_en, d_mem_write_en, d_mem_rw_size, d_mem_address [1:0]})
6 'b1x0001 : enable_1 = 1;
6 'b1x0100 : enable_1 = 1;
6 'b1x1000 : enable_1 = 1;
default : enable_1 = 0;
endcase
//Generation of write data input and write enable for instance d_mem_byte_2:
casex ({d_mem_en, d_mem_write_en, d_mem_rw_size, d_mem_address [1:0]})
6 'b110010 : begin
write_data_2 = d_mem_data_in [7:0];
write_enable_2 = 1;
end
6 'b110110 : begin
write_data_2 = d_mem_data_in [15:8];
write_enable_2 = 1;
end
6 'b111000 : begin
write_data_2 = d_mem_data_in [15:8];
write_enable_2 = 1;
end
default : begin
write_data_2 = 0;
write_enable_2 = 0;
end
endcase
casex ({d_mem_en, d_mem_write_en, d_mem_rw_size, d_mem_address [1:0]})
6 'b1x0010 : enable_2 = 1;
6 'b1x0110 : enable_2 = 1;
6 'b1x1000 : enable_2 = 1;
default : enable_2 = 0;
endcase

//Generation of write data input and write enable for instance d_mem_byte_3:
casex ({d_mem_en, d_mem_write_en, d_mem_rw_size, d_mem_address [1:0]})
6 'b110011 : begin write_data_3 = d_mem_data_in [7:0];
write_enable_3 = 1; end
6 'b110110 : begin write_data_3 = d_mem_data_in [7:0];
write_enable_3 = 1; end
6 'b111000 : begin write_data_3 = d_mem_data_in [7:0];
write_enable_3 = 1; end
default :        begin write_data_3 = 0;
write_enable_3 = 0; end
endcase
casex ({d_mem_en, d_mem_write_en, d_mem_rw_size, d_mem_address [1:0]})
6 'b1x0011 : enable_3 = 1;
6 'b1x0110 : enable_3 = 1;
6 'b1x1000 : enable_3 = 1;
default : enable_3 = 0;
endcase

//Generation of address input and clock input for the four instances of the 4k x 8-bit BRAM
address_0 = d_mem_address [13:2];
address_1 = d_mem_address [13:2];
address_2 = d_mem_address [13:2];
address_3 = d_mem_address [13:2];
//Generation of clock input for the four instances of the 4k x 8-bit BRAM
clock_0 = d_mem_clock;
clock_1 = d_mem_clock;
clock_2 = d_mem_clock;
clock_3 = d_mem_clock;

/* You can now instantiate your 4k x 8-bit BRAM four times using instance names  d_mem_byte_0, d_mem_byte_1, d_mem_byte_2, d_mem_byte_3 and connect the appropriate inputs required by each one of them (that have already been generated in the earlier part of the code). Also, connect the outputs of the four instances to the corresponding bytes of the output d_mem_out of the module data_mem_16kx8
Please note that in Verilog a register can connect to an input port of an instance of a module.
Please also note that in Verilog an output port of an instantiated module can be connected directly to an output port of the top level module without explicitly declaring an intermediate wire */
end
endmodule
/* after developing the module, test it out for all types of read/write accesses through extensive simulation of test cases */