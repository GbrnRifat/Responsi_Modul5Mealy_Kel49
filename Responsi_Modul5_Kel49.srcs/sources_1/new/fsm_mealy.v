
module fsm_mealy (
    input  wire        clk,          // Clock utama 100 MHz
    input  wire        reset,        // Reset asinkron (aktif HIGH)
    input  wire        ce,           // Clock enable dari tombol Enter (BTNC)
    input  wire        c1,           // Input koin Rp500 (SW0)
    input  wire        c2,           // Input koin Rp1000 (SW1)
    output reg         y,            // Output: minuman keluar (Mealy)
    output reg         ch,           // Output: kembalian Rp500 (Mealy)
    output wire [1:0]  state_display // Kode state saat ini untuk display
);

    // =========================================================================
    // Definisi State menggunakan parameter (Gray-like untuk keandalan)
    // =========================================================================
    parameter S0 = 2'b00; // IDLE - saldo Rp0
    parameter S1 = 2'b01; // Saldo Rp500
    parameter S2 = 2'b10; // Saldo Rp1000
    parameter S3 = 2'b11; // Saldo Rp1500 - Dispense

    reg [1:0] curr_state; // Register state saat ini
    reg [1:0] next_state; // Nilai state berikutnya (combinational)

    // Ekspor kode state untuk 7-segment
    assign state_display = curr_state;

    // =========================================================================
    // BAGIAN SEQUENTIAL - Register state (flip-flop D)
    // State update terjadi pada rising edge clock JIKA ce=1 (tombol ditekan)
    // Reset asinkron mengembalikan ke S0
    // =========================================================================
    always @(posedge clk or posedge reset) begin
        if (reset)
            curr_state <= S0;
        else if (ce)
            curr_state <= next_state;
        // Jika ce=0, state tidak berubah (menunggu tombol ditekan)
    end

    // =========================================================================
    // BAGIAN KOMBINASIONAL - Logika Next State + Output (FSM Mealy)
    // Output ditentukan oleh curr_state DAN input (c1, c2)
    //
    // Implementasi langsung dari K-Map dan tabel kebenaran
    // =========================================================================
    always @(*) begin
        // Nilai default (mencegah latch)
        next_state = S0;
        y          = 1'b0;
        ch         = 1'b0;

        case (curr_state)
            // -----------------------------------------------------------------
            // S0: IDLE - saldo Rp0
            //   c1=1 (Rp500) ? S1    | y=0, ch=0
            //   c2=1 (Rp1000)? S2    | y=0, ch=0
            //   lainnya       ? S0   | y=0, ch=0
            // -----------------------------------------------------------------
            S0: begin
                y  = 1'b0;
                ch = 1'b0;
                if (c1 && !c2)
                    next_state = S1;      // +Rp500 ? saldo Rp500
                else if (!c1 && c2)
                    next_state = S2;      // +Rp1000 ? saldo Rp1000
                else
                    next_state = S0;      // Tidak ada koin ? tetap
            end

            // -----------------------------------------------------------------
            // S1: Saldo Rp500
            //   c1=1 (Rp500) ? S2    | y=0, ch=0  (+500 ? 1000)
            //   c2=1 (Rp1000)? S3    | y=0, ch=0  (+1000 ? 1500 ? dispense)
            //   lainnya       ? S1   | y=0, ch=0  (tunggu)
            // -----------------------------------------------------------------
            S1: begin
                y  = 1'b0;
                ch = 1'b0;
                if (c1 && !c2)
                    next_state = S2;      // +Rp500 ? saldo Rp1000
                else if (!c1 && c2)
                    next_state = S3;      // +Rp1000 ? saldo Rp1500
                else
                    next_state = S1;      // Tidak ada koin ? tunggu
            end

            // -----------------------------------------------------------------
            // S2: Saldo Rp1000
            //   c1=1 (Rp500) ? S3    | y=0, ch=0  (+500 ? 1500 ? dispense)
            //   c2=1 (Rp1000)? S0    | y=1, ch=1  (1000+1000=2000, kembalian 500)
            //     ? MEALY: y=1 dan ch=1 terjadi di state S2 saat input c2=1
            //   lainnya       ? S2   | y=0, ch=0  (tunggu)
            // -----------------------------------------------------------------
            S2: begin
                if (c1 && !c2) begin
                    next_state = S3;      // +Rp500 ? saldo Rp1500
                    y  = 1'b0;
                    ch = 1'b0;
                end
                else if (!c1 && c2) begin
                    next_state = S0;      // +Rp1000 ? dispense + kembalian
                    y  = 1'b1;           // Minuman keluar (Mealy output)
                    ch = 1'b1;           // Kembalian Rp500 (Mealy output)
                end
                else begin
                    next_state = S2;      // Tunggu input
                    y  = 1'b0;
                    ch = 1'b0;
                end
            end

            // -----------------------------------------------------------------
            // S3: Saldo Rp1500 - AUTO DISPENSE
            //   Saat memasuki S3, minuman langsung keluar (y=1)
            //   Kemudian state kembali ke S0 pada clock berikutnya
            //   Berlaku untuk SEMUA input (c1=0/1, c2=0)
            //     ? MEALY: y=1 terjadi di state S3 untuk semua input valid
            // -----------------------------------------------------------------
            S3: begin
                next_state = S0;          // Selalu kembali ke IDLE
                y  = 1'b1;               // Minuman keluar
                ch = 1'b0;               // Tidak ada kembalian (pas Rp1500)
            end

            // -----------------------------------------------------------------
            // Default: kembali ke S0 (safety fallback)
            // -----------------------------------------------------------------
            default: begin
                next_state = S0;
                y  = 1'b0;
                ch = 1'b0;
            end
        endcase
    end

endmodule