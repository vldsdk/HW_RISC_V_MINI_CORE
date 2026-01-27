module dual_port_memory
  #(
    parameter int DEPTH      = 1024,
    parameter string INIT_FILE = "firmware.hex"
  )
  (
    input  logic        clk,
    input  logic        rst_n,

    // --- Port A: Instruction Interface (Read Only) ---
    input  logic        req_a,      // Chip Select A
    input  logic [31:0] addr_a,     // Address A (Byte addressing)
    output logic [31:0] rdata_a,    // DData A

    // --- Port B: Data Interface (Read / Write) ---
    input  logic        req_b,      // Chip Select B
    input  logic        we_b,       // Write Enable B (Master switch)
    input  logic [3:0]  be_b,       // Byte Enable B (Pre Store Byte/Half)
    input  logic [31:0] addr_b,     // Address B
    input  logic [31:0] wdata_b,    // Data to write B
    output logic [31:0] rdata_b     // Read data B
  );

  // Memory Array
  logic [31:0] mem [DEPTH];

  // Initialization (Shared for program and data)
  initial begin
    for (int i = 0; i < DEPTH; i++) mem[i] = 32'h0;
    if (INIT_FILE != "") $readmemh(INIT_FILE, mem);
  end

  // Index computation
  localparam int ADDRWIDTH = $clog2(DEPTH);

  logic [ADDRWIDTH-1:0] addr_a_word;
  logic [ADDRWIDTH-1:0] addr_b_word;

  assign addr_a_word = addr_a[ADDRWIDTH+1:2];
  assign addr_b_word = addr_b[ADDRWIDTH+1:2];

  // --- Port A Logic (Synchronous Read) ---
  always_ff @(posedge clk) begin
    if (req_a) begin
      rdata_a <= mem[addr_a_word];
    end
  end

  // --- Port B Logic (Synchronous Read / Write) ---
  always_ff @(posedge clk) begin
    if (req_b) begin
      // Write (s Byte Enable)
      if (we_b) begin
        if (be_b[0]) mem[addr_b_word][7:0]   <= wdata_b[7:0];
        if (be_b[1]) mem[addr_b_word][15:8]  <= wdata_b[15:8];
        if (be_b[2]) mem[addr_b_word][23:16] <= wdata_b[23:16];
        if (be_b[3]) mem[addr_b_word][31:24] <= wdata_b[31:24];
      end

      // Read
      rdata_b <= mem[addr_b_word];
    end
  end

endmodule
