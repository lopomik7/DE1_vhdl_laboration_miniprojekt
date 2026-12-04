module debounce_fsmd_Brtl_1000000
  (input  clk,
   input  signal_in,
   output signal_db);
  reg sync_meta;
  reg sync_in;
  reg stable;
  reg [19:0] count;
  wire n48;
  wire [31:0] n49;
  wire n51;
  wire [31:0] n52;
  wire [31:0] n54;
  wire [19:0] n55;
  wire n56;
  wire [19:0] n58;
  wire n59;
  wire [19:0] n61;
  reg n65;
  reg n66;
  reg n67;
  reg [19:0] n68;
  assign signal_db = stable; //(module output)
  /*# ../src/debounce_fsmd.vhd:20:12 */
  always @*
    sync_meta = n65; // (isignal)
  initial
    sync_meta = 1'b1;
  /*# ../src/debounce_fsmd.vhd:21:12 */
  always @*
    sync_in = n66; // (isignal)
  initial
    sync_in = 1'b1;
  /*# ../src/debounce_fsmd.vhd:22:12 */
  always @*
    stable = n67; // (isignal)
  initial
    stable = 1'b1;
  /*# ../src/debounce_fsmd.vhd:23:12 */
  always @*
    count = n68; // (isignal)
  initial
    count = 20'b00000000000000000000;
  /*# ../src/debounce_fsmd.vhd:39:24 */
  assign n48 = sync_in == stable;
  /*# ../src/debounce_fsmd.vhd:41:25 */
  assign n49 = {12'b0, count};  // uext
  /*# ../src/debounce_fsmd.vhd:41:25 */
  assign n51 = n49 == 32'b00000000000011110100001000111111;
  /*# ../src/debounce_fsmd.vhd:45:32 */
  assign n52 = {12'b0, count};  // uext
  /*# ../src/debounce_fsmd.vhd:45:32 */
  assign n54 = n52 + 32'b00000000000000000000000000000001;
  /*# ../src/debounce_fsmd.vhd:45:26 */
  assign n55 = n54[19:0];  // trunc
  /*# ../src/debounce_fsmd.vhd:41:13 */
  assign n56 = n51 ? sync_in : stable;
  /*# ../src/debounce_fsmd.vhd:41:13 */
  assign n58 = n51 ? 20'b00000000000000000000 : n55;
  /*# ../src/debounce_fsmd.vhd:39:13 */
  assign n59 = n48 ? stable : n56;
  /*# ../src/debounce_fsmd.vhd:39:13 */
  assign n61 = n48 ? 20'b00000000000000000000 : n58;
  /*# ../src/debounce_fsmd.vhd:28:9 */
  always @(posedge clk)
    n65 <= signal_in;
  initial
    n65 = 1'b1;
  /*# ../src/debounce_fsmd.vhd:28:9 */
  always @(posedge clk)
    n66 <= sync_meta;
  initial
    n66 = 1'b1;
  /*# ../src/debounce_fsmd.vhd:38:9 */
  always @(posedge clk)
    n67 <= n59;
  initial
    n67 = 1'b1;
  /*# ../src/debounce_fsmd.vhd:38:9 */
  always @(posedge clk)
    n68 <= n61;
  initial
    n68 = 20'b00000000000000000000;
endmodule

module encoder_led_top
  (input  clk,
   input  enc_A,
   input  enc_B,
   output [15:0] led);
  wire enc_a_db;
  reg enc_b_meta;
  reg enc_b_sync;
  reg enc_a_prev;
  reg [15:0] led_reg;
  wire n15;
  wire n16;
  wire n17;
  wire n18;
  wire [14:0] n19;
  wire [15:0] n20;
  wire [14:0] n21;
  wire n22;
  wire [15:0] n23;
  wire [15:0] n24;
  reg n29;
  reg n30;
  reg n31;
  wire [15:0] n32;
  reg [15:0] n33;
  assign led = led_reg; //(module output)
  /*# ../src/encoder_led_top.vhd:21:12 */
  always @*
    enc_b_meta = n29; // (isignal)
  initial
    enc_b_meta = 1'b1;
  /*# ../src/encoder_led_top.vhd:22:12 */
  always @*
    enc_b_sync = n30; // (isignal)
  initial
    enc_b_sync = 1'b1;
  /*# ../src/encoder_led_top.vhd:23:12 */
  always @*
    enc_a_prev = n31; // (isignal)
  initial
    enc_a_prev = 1'b1;
  /*# ../src/encoder_led_top.vhd:24:12 */
  always @*
    led_reg = n33; // (isignal)
  initial
    led_reg = 16'b1000000000000000;
  /*# ../src/encoder_led_top.vhd:27:5 */
  debounce_fsmd_Brtl_1000000 debounce_a (
    .clk(clk),
    .signal_in(enc_A),
    .signal_db(enc_a_db));
  /*# ../src/encoder_led_top.vhd:52:27 */
  assign n15 = ~enc_a_prev;
  /*# ../src/encoder_led_top.vhd:52:33 */
  assign n16 = enc_a_db & n15;
  /*# ../src/encoder_led_top.vhd:53:31 */
  assign n17 = ~enc_b_sync;
  /*# ../src/encoder_led_top.vhd:55:39 */
  assign n18 = led_reg[0]; // extract
  /*# ../src/encoder_led_top.vhd:55:52 */
  assign n19 = led_reg[15:1]; // extract
  /*# ../src/encoder_led_top.vhd:55:43 */
  assign n20 = {n18, n19};
  /*# ../src/encoder_led_top.vhd:58:39 */
  assign n21 = led_reg[14:0]; // extract
  /*# ../src/encoder_led_top.vhd:58:62 */
  assign n22 = led_reg[15]; // extract
  /*# ../src/encoder_led_top.vhd:58:53 */
  assign n23 = {n21, n22};
  /*# ../src/encoder_led_top.vhd:53:17 */
  assign n24 = n17 ? n20 : n23;
  /*# ../src/encoder_led_top.vhd:38:9 */
  always @(posedge clk)
    n29 <= enc_B;
  initial
    n29 = 1'b1;
  /*# ../src/encoder_led_top.vhd:38:9 */
  always @(posedge clk)
    n30 <= enc_b_meta;
  initial
    n30 = 1'b1;
  /*# ../src/encoder_led_top.vhd:49:9 */
  always @(posedge clk)
    n31 <= enc_a_db;
  initial
    n31 = 1'b1;
  /*# ../src/encoder_led_top.vhd:49:9 */
  assign n32 = n16 ? n24 : led_reg;
  /*# ../src/encoder_led_top.vhd:49:9 */
  always @(posedge clk)
    n33 <= n32;
  initial
    n33 = 16'b1000000000000000;
endmodule

