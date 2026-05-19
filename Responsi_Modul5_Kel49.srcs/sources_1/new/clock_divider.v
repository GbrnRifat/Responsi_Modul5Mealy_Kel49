module clock_divider (
    input  wire clk_100MHz, // Clock utama 100 MHz
    input  wire reset,       // Reset asinkron (aktif HIGH)
    output reg  led_hb       // LED heartbeat (LD15) - berkedip 1 Hz
);

    // Counter untuk pembagi clock
    localparam MAX_COUNT = 50_000_000; // 0.5 detik ? toggle ? 1 Hz
    reg [25:0] count;

    always @(posedge clk_100MHz or posedge reset) begin
        if (reset) begin
            count  <= 26'd0;
            led_hb <= 1'b0;
        end
        else begin
            if (count >= MAX_COUNT - 1) begin
                count  <= 26'd0;
                led_hb <= ~led_hb; // Toggle LED setiap 0.5 detik
            end
            else begin
                count <= count + 1'b1;
            end
        end
    end

endmodule