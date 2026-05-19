module display (
    input  wire        clk,
    input  wire        c1_in,
    input  wire        c2_in,
    input  wire        y_out,
    input  wire        ch_out,
    input  wire [1:0]  state,
    output reg  [6:0]  seg,
    output reg  [7:0]  an
);

    // ============================================================
    // Scan counter untuk multiplexing display
    // ============================================================
    reg [16:0] scan_cnt = 0;

    wire [2:0] digit_sel;
    assign digit_sel = scan_cnt[16:14];

    always @(posedge clk) begin
        scan_cnt <= scan_cnt + 1'b1;
    end

    // ============================================================
    // 7-segment encoding (active LOW)
    // urutan bit = gfedcba
    // ============================================================
    localparam SEG_0     = 7'b1000000;
    localparam SEG_1     = 7'b1111001;
    localparam SEG_2     = 7'b0100100;
    localparam SEG_3     = 7'b0110000;

    localparam SEG_S     = 7'b0010010;
    localparam SEG_T     = 7'b0000111;
    localparam SEG_Y     = 7'b0010001;
    localparam SEG_C     = 7'b1000110;

    localparam SEG_BLANK = 7'b1111111;

    // ============================================================
    // Multiplex display
    // ============================================================
    always @(*) begin

        // semua digit OFF
        an  = 8'b11111111;
        seg = SEG_BLANK;

        // aktifkan digit tertentu
        an[digit_sel] = 1'b0;

        case (digit_sel)

            // ====================================================
            // Digit 7 = huruf C
            // ====================================================
            3'd7: begin
                seg = SEG_C;
            end

            // ====================================================
            // Digit 6 = c2 (SW1 / Rp1000)
            // ====================================================
            3'd6: begin
                seg = (c2_in) ? SEG_1 : SEG_0;
            end

            // ====================================================
            // Digit 5 = c1 (SW0 / Rp500)
            // ====================================================
            3'd5: begin
                seg = (c1_in) ? SEG_1 : SEG_0;
            end

            // ====================================================
            // Digit 4 = huruf y
            // ====================================================
            3'd4: begin
                seg = SEG_Y;
            end

            // ====================================================
            // Digit 3 = output y
            // ====================================================
            3'd3: begin
                seg = (y_out) ? SEG_1 : SEG_0;
            end

            // ====================================================
            // Digit 2 = huruf S
            // ====================================================
            3'd2: begin
                seg = SEG_S;
            end

            // ====================================================
            // Digit 1 = huruf t
            // ====================================================
            3'd1: begin
                seg = SEG_T;
            end

            // ====================================================
            // Digit 0 = nomor state FSM
            // ====================================================
            3'd0: begin
                case (state)
                    2'b00: seg = SEG_0;
                    2'b01: seg = SEG_1;
                    2'b10: seg = SEG_2;
                    2'b11: seg = SEG_3;
                    default: seg = SEG_0;
                endcase
            end

            default: begin
                seg = SEG_BLANK;
            end

        endcase
    end

endmodule