module fsm6
  (input  clk,
   input  reset,
   input  go,
   output z);
  reg [2:0] state_reg;
  reg [2:0] state_next;
  wire [2:0] n7;
  wire [2:0] n13;
  wire n15;
  wire n17;
  wire n19;
  wire n21;
  wire n23;
  wire n25;
  wire [5:0] n26;
  reg [2:0] n33;
  wire n37;
  wire n40;
  wire n43;
  wire n46;
  wire n49;
  wire n52;
  wire [5:0] n53;
  reg n55;
  reg [2:0] n56;
  assign z = n55; //(module output)
  /*# ../src/fsm6.vhd:12:10 */
  always @*
    state_reg = n56; // (isignal)
  initial
    state_reg = 3'b000;
  /*# ../src/fsm6.vhd:12:21 */
  always @*
    state_next = n33; // (isignal)
  initial
    state_next = 3'b000;
  /*# ../src/fsm6.vhd:18:7 */
  assign n7 = reset ? 3'b000 : state_next;
  /*# ../src/fsm6.vhd:29:21 */
  assign n13 = go ? 3'b001 : state_reg;
  /*# ../src/fsm6.vhd:29:7 */
  assign n15 = state_reg == 3'b000;
  /*# ../src/fsm6.vhd:30:7 */
  assign n17 = state_reg == 3'b001;
  /*# ../src/fsm6.vhd:31:7 */
  assign n19 = state_reg == 3'b010;
  /*# ../src/fsm6.vhd:32:7 */
  assign n21 = state_reg == 3'b011;
  /*# ../src/fsm6.vhd:33:7 */
  assign n23 = state_reg == 3'b100;
  /*# ../src/fsm6.vhd:34:7 */
  assign n25 = state_reg == 3'b101;
  /*# ../src/fsm6.vhd:28:5 */
  assign n26 = {n25, n23, n21, n19, n17, n15};
  /*# ../src/fsm6.vhd:28:5 */
  always @*
    case (n26)
      6'b100000: n33 = 3'b000;
      6'b010000: n33 = 3'b101;
      6'b001000: n33 = 3'b100;
      6'b000100: n33 = 3'b011;
      6'b000010: n33 = 3'b010;
      6'b000001: n33 = n13;
      default: n33 = 3'bX;
    endcase
  /*# ../src/fsm6.vhd:39:14 */
  assign n37 = state_reg == 3'b000;
  /*# ../src/fsm6.vhd:39:28 */
  assign n40 = state_reg == 3'b001;
  /*# ../src/fsm6.vhd:39:42 */
  assign n43 = state_reg == 3'b010;
  /*# ../src/fsm6.vhd:40:14 */
  assign n46 = state_reg == 3'b011;
  /*# ../src/fsm6.vhd:40:29 */
  assign n49 = state_reg == 3'b100;
  /*# ../src/fsm6.vhd:40:44 */
  assign n52 = state_reg == 3'b101;
  /*# ../src/fsm6.vhd:38:3 */
  assign n53 = {n52, n49, n46, n43, n40, n37};
  /*# ../src/fsm6.vhd:38:3 */
  always @*
    case (n53)
      6'b100000: n55 = 1'b0;
      6'b010000: n55 = 1'b1;
      6'b001000: n55 = 1'b0;
      6'b000100: n55 = 1'b1;
      6'b000010: n55 = 1'b1;
      6'b000001: n55 = 1'b0;
      default: n55 = 1'bX;
    endcase
  /*# ../src/fsm6.vhd:17:5 */
  always @(posedge clk)
    n56 <= n7;
  initial
    n56 = 3'b000;
endmodule

