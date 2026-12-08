//============================================================================
//
//  Menu for MiSTer.
//  Copyright (C) 2017-2020 Sorgelig
//
//
//  This program is free software; you can redistribute it and/or modify it
//  under the terms of the GNU General Public License as published by the Free
//  Software Foundation; either version 2 of the License, or (at your option)
//  any later version.
//
//  This program is distributed in the hope that it will be useful, but WITHOUT
//  ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or
//  FITNESS FOR A PARTICULAR PURPOSE.  See the GNU General Public License for
//  more details.
//
//  You should have received a copy of the GNU General Public License along
//  with this program; if not, write to the Free Software Foundation, Inc.,
//  51 Franklin Street, Fifth Floor, Boston, MA 02110-1301 USA.
//
//============================================================================

module emu
(
	//Master input clock
	input         CLK_50M,

	//Async reset from top-level module.
	//Can be used as initial reset.
	input         RESET,

	//Must be passed to hps_io module
	inout  [45:0] HPS_BUS,

	//Base video clock. Usually equals to CLK_SYS.
	output        CLK_VIDEO,

	//Multiple resolutions are supported using different CE_PIXEL rates.
	//Must be based on CLK_VIDEO
	output        CE_PIXEL,

	//Video aspect ratio for HDMI. Most retro systems have ratio 4:3.
	//if VIDEO_ARX[12] or VIDEO_ARY[12] is set then [11:0] contains scaled size instead of aspect ratio.
	output [12:0] VIDEO_ARX,
	output [12:0] VIDEO_ARY,

	output  [7:0] VGA_R,
	output  [7:0] VGA_G,
	output  [7:0] VGA_B,
	output        VGA_HS,
	output        VGA_VS,
	output        VGA_DE,    // = ~(VBlank | HBlank)
	output        VGA_F1,
	output [1:0]  VGA_SL,
	output        VGA_SCALER, // Force VGA scaler
	output        VGA_DISABLE, // analog out is off

	input  [11:0] HDMI_WIDTH,
	input  [11:0] HDMI_HEIGHT,
	output        HDMI_FREEZE,
	output        HDMI_BLACKOUT,
	output        HDMI_BOB_DEINT,

`ifdef MENU_CORE
	input   [5:0] LFB_FMT,
	input  [31:0] LFB_BASE,
	input  [11:0] LFB_WIDTH,
	input  [11:0] LFB_HEIGHT,
	input  [13:0] LFB_STRIDE,
`endif

`ifdef MISTER_FB
	// Use framebuffer in DDRAM
	// FB_FORMAT:
	//    [2:0] : 011=8bpp(palette) 100=16bpp 101=24bpp 110=32bpp
	//    [3]   : 0=16bits 565 1=16bits 1555
	//    [4]   : 0=RGB  1=BGR (for 16/24/32 modes)
	//
	// FB_STRIDE either 0 (rounded to 256 bytes) or multiple of pixel size (in bytes)
	output        FB_EN,
	output  [4:0] FB_FORMAT,
	output [11:0] FB_WIDTH,
	output [11:0] FB_HEIGHT,
	output [31:0] FB_BASE,
	output [13:0] FB_STRIDE,
	input         FB_VBL,
	input         FB_LL,
	output        FB_FORCE_BLANK,

`ifdef MISTER_FB_PALETTE
	// Palette control for 8bit modes.
	// Ignored for other video modes.
	output        FB_PAL_CLK,
	output  [7:0] FB_PAL_ADDR,
	output [23:0] FB_PAL_DOUT,
	input  [23:0] FB_PAL_DIN,
	output        FB_PAL_WR,
`endif
`endif

	output        LED_USER,  // 1 - ON, 0 - OFF.

	// b[1]: 0 - LED status is system status OR'd with b[0]
	//       1 - LED status is controled solely by b[0]
	// hint: supply 2'b00 to let the system control the LED.
	output  [1:0] LED_POWER,
	output  [1:0] LED_DISK,

	// I/O board button press simulation (active high)
	// b[1]: user button
	// b[0]: osd button
	output  [1:0] BUTTONS,

	input         CLK_AUDIO, // 24.576 MHz
	output [15:0] AUDIO_L,
	output [15:0] AUDIO_R,
	output        AUDIO_S,   // 1 - signed audio samples, 0 - unsigned
	output  [1:0] AUDIO_MIX, // 0 - no mix, 1 - 25%, 2 - 50%, 3 - 100% (mono)

	//ADC
	inout   [3:0] ADC_BUS,

	//SD-SPI
	output        SD_SCK,
	output        SD_MOSI,
	input         SD_MISO,
	output        SD_CS,
	input         SD_CD,

	//High latency DDR3 RAM interface
	//Use for non-critical time purposes
	output        DDRAM_CLK,
	input         DDRAM_BUSY,
	output  [7:0] DDRAM_BURSTCNT,
	output [28:0] DDRAM_ADDR,
	input  [63:0] DDRAM_DOUT,
	input         DDRAM_DOUT_READY,
	output        DDRAM_RD,
	output [63:0] DDRAM_DIN,
	output  [7:0] DDRAM_BE,
	output        DDRAM_WE,

	//SDRAM interface with lower latency
	output        SDRAM_CLK,
	output        SDRAM_CKE,
	output [12:0] SDRAM_A,
	output  [1:0] SDRAM_BA,
	inout  [15:0] SDRAM_DQ,
	output        SDRAM_DQML,
	output        SDRAM_DQMH,
	output        SDRAM_nCS,
	output        SDRAM_nCAS,
	output        SDRAM_nRAS,
	output        SDRAM_nWE,

`ifdef MISTER_DUAL_SDRAM
	//Secondary SDRAM
	//Set all output SDRAM_* signals to Z ASAP if SDRAM2_EN is 0
	input         SDRAM2_EN,
	output        SDRAM2_CLK,
	output [12:0] SDRAM2_A,
	output  [1:0] SDRAM2_BA,
	inout  [15:0] SDRAM2_DQ,
	output        SDRAM2_nCS,
	output        SDRAM2_nCAS,
	output        SDRAM2_nRAS,
	output        SDRAM2_nWE,
`endif

	input         UART_CTS,
	output        UART_RTS,
	input         UART_RXD,
	output        UART_TXD,
	output        UART_DTR,
	input         UART_DSR,

	// Open-drain User port.
	// 0 - D+/RX
	// 1 - D-/TX
	// 2..6 - USR2..USR6
	// Set USER_OUT to 1 to read from USER_IN.
// [MiSTer-DB9 BEGIN] - DB9/SNAC8 support
	output        USER_OSD,
	output  [7:0] USER_PP,
	input   [7:0] USER_IN,
	output  [7:0] USER_OUT,
// [MiSTer-DB9 END]

	input         OSD_STATUS
);

// [MiSTer-DB9 BEGIN] - DB9/SNAC8 support with Saturn autodetection.
// Always-free: this is the menu / boot core, so all DB9MD/DB15/Saturn detection
// runs unconditionally — a user with only a Saturn pad must be able to navigate
// the OSD even without db9pro.key (boot-core exception, mirrors InputTest_MiSTer).
// The key check lives entirely in Main_MiSTer (db9_key_saturn_unlocked), which
// suppresses the shm "Saturn" write and pops a one-shot OSD alert.
wire         CLK_JOY = CLK_50M;         //Assign clock between 40-50Mhz
wire         JOY_CLK, JOY_LOAD, JOY_SPLIT, JOY_SPLIT_SAT, JOY_MDSEL, JOY_SAT_S0, JOY_SAT_S1;

// Saturn autodetection using direct pin sensing.
//
// When all USER_IO pins float (settle phase), pull-ups set S0=S1=1 which
// puts any connected Saturn pad in the ID phase where D1=D0=0.  We detect
// this signature directly on USER_IN[0]/USER_IN[1] — no scan needed.
// Only after confirming a Saturn pad is present do we enter full probing.
//
// At boot saturn_probe=1 from init so the module starts with real inputs
// immediately (no prior DB15 overdrive, no settle needed).
//
// States: idle → settle(10ms, check D1=D0) → probe(5ms) → settle ...
reg saturn_active = 1'b0;
reg saturn_probe = 1'b1;
reg saturn_settle = 1'b0;
// Saturn FSM is ungated here: this is the menu / boot core, so a user with
// only a Saturn pad must be able to navigate the OSD even without the key
// file (mirrors InputTest_MiSTer's diagnostic-core exception).
wire saturn_mode = saturn_active | saturn_probe;

wire         saturn_any = saturn_mode | saturn_settle;
wire   [5:0] JOY_MDIN      = (~saturn_any & db9md_ena) ? {USER_IN[6],USER_IN[3],USER_IN[5],USER_IN[7],USER_IN[1],USER_IN[2]} : '1;
wire         JOY_DATA       = (~saturn_any & ~db9md_ena) ? USER_IN[5] : '1;
wire   [3:0] JOY_SATURN_IN  = saturn_mode ? {USER_IN[3],USER_IN[5],USER_IN[0],USER_IN[1]} : '1;
wire         JOYDBSATURN_1_VALID, JOYDBSATURN_2_VALID;
// joy_raw_mode: report DB9-active to Main_MiSTer whenever any controller is in use.
// Encoding: 00=Off, 01=Saturn, 10=DB9MD, 11=DB15. The Saturn arm is reported
// unconditionally; Main_MiSTer's shm writer suppresses "Saturn" when the key
// file is missing (avoiding the stuck-core auto-select cascade).
wire   [1:0] joy_raw_mode   = saturn_active             ? 2'b01 :  // Saturn
                              db9md_ena                 ? 2'b10 :  // DB9MD
                              (db9_1p_ena | db9_2p_ena) ? 2'b11 :  // DB15
                                                          2'b00;   // Off

// MT32-pi on the user port (BCLK detector below): release every pin and keep
// the whole DB9 path inert so I2S/I2C traffic is never read as a pad.
wire         mt32_present;
assign       USER_OUT  = mt32_present ? 8'hFF
                        : saturn_mode ? {1'b1,JOY_SAT_S1,1'b1,JOY_SAT_S0,1'b1,JOY_SPLIT_SAT,2'b11}
                        : saturn_any  ? 8'hFF
                        : db9md_ena   ? {3'b111,JOY_SPLIT,3'b111,JOY_MDSEL}
                        :               {6'b111011,JOY_CLK,JOY_LOAD};
// USER_PP: per-pin push-pull mask. Saturn (S0/S1/SPLIT) on pins 6/4/2;
// DB9MD (SELECT/TH) on pins 0/4; DB15 (LOAD/CLK) on pins 0/1; Off=0.
assign       USER_PP   = mt32_present ? 8'b00000000
                       : saturn_mode ? 8'b01010100
                       : saturn_any  ? 8'b00000000
                       : db9md_ena   ? 8'b00010001
                       :               8'b00000011;
assign       USER_OSD  = JOY_DB1[10] & JOY_DB1[6];

reg db15_disable = 1'b0;
reg db9md_ena = 1'b0;
reg db9_1p_ena = 1'b0, db9_2p_ena = 1'b0;
wire db9_status = db9md_ena ? 1'b1 : USER_IN[7];
wire db15_idle = ~(|JOYDB15_1[11:0] | |JOYDB15_2[11:0]);
reg [19:0] saturn_probe_cnt = 20'd0;
reg  [1:0] saturn_cycle_cnt = 2'd0;
// USER_IN[7] DB9MD detect: normal DB15/idle takeover is immediate;
// transition windows debounce IO[7] for ~1 ms to reject plug-mate noise.
// Once active, presence is tracked from the MD TH-low D1/D0=00 signature.
reg [15:0] db9md_lo_cnt = 16'd0;
reg [19:0] db9md_absent_cnt = 20'd0;
localparam [15:0] DB9MD_DEBOUNCE = 16'd49999; // ~1 ms at 50 MHz clk_sys
localparam [19:0] DB9MD_ABSENT_DELAY = 20'd999999; // ~10 ms at 50 MHz clk_sys
reg [15:0] db15_disable_cnt = 16'd0;
reg [19:0] db15_recover_cnt = 20'd0;
reg [19:0] db15_arm_delay_cnt = 20'd0;
localparam [15:0] DB15_DISABLE_DEBOUNCE = 16'd49999; // ~1 ms at 50 MHz clk_sys
localparam [19:0] DB15_RECOVER_DELAY = 20'd999999;   // ~10 ms at 50 MHz clk_sys
localparam [19:0] DB15_ARM_DELAY = 20'd999999;       // ~10 ms — armed on every controller-state→0 transition (Saturn drop, DB9MD removal)
wire db9md_detect_low = ~db9md_ena & ~db9_status;
wire db9md_debounce_active = saturn_any | (db15_arm_delay_cnt != 20'd0);
wire db9md_present_signature = db9md_ena & ~JOY_MDSEL & ~USER_IN[1] & ~USER_IN[2];
wire db15_disable_pins_low = ~USER_IN[6] || ~USER_IN[2] || ~USER_IN[3];
wire db15_disable_armed = ~saturn_any & ~db9md_ena & ~db9md_detect_low & (db15_arm_delay_cnt == 20'd0);

// Common counter-reset bank used by every transition that hands DB9 over to a
// fresh detection window (DB9MD removal, Saturn-active disconnect, DB9MD
// immediate-latch). Per-site state changes (db9md_ena, db15_disable, the arm
// delay) stay at the call site so each transition keeps its specific intent.
task automatic reset_db9_debounce;
	begin
		db9md_lo_cnt     <= 16'd0;
		db9md_absent_cnt <= 20'd0;
		db15_disable_cnt <= 16'd0;
		db15_recover_cnt <= 20'd0;
	end
endtask

always @(posedge clk_sys)
 begin
	if(db15_arm_delay_cnt != 20'd0) db15_arm_delay_cnt <= db15_arm_delay_cnt - 1'd1;

	// DB9MD physical removal: a connected Mega Drive pad periodically returns
	// D1=D0=0 while TH/SELECT is low. If that signature vanishes for ~10 ms,
	// open DB15 and mask the next plug-in window.
	if(db9md_ena) begin
		if(db9md_present_signature) db9md_absent_cnt <= 20'd0;
		else if(db9md_absent_cnt < DB9MD_ABSENT_DELAY) db9md_absent_cnt <= db9md_absent_cnt + 1'b1;
		else begin
			db9md_ena <= 1'b0;
			db15_disable <= 1'b0;
			reset_db9_debounce;
			db15_arm_delay_cnt <= DB15_ARM_DELAY;
		end
	end
	else db9md_absent_cnt <= 20'd0;

	// DB9MD detection: immediate in normal idle/DB15 mode, debounced during
	// Saturn phases and the post-transition recovery mask.
	if(db9md_detect_low) begin
		if(db9md_debounce_active) begin
			if(db9md_lo_cnt < DB9MD_DEBOUNCE) db9md_lo_cnt <= db9md_lo_cnt + 1'b1;
			else                              db9md_ena    <= 1'b1;
		end
		else begin
			db9md_ena <= 1'b1;
			reset_db9_debounce;
		end
	end
	else db9md_lo_cnt <= 16'd0;
	// DB15 disable latch, debounced and masked during Saturn/probe/recovery windows.
	if(~db15_disable_armed || ~db15_disable_pins_low) begin
		db15_disable_cnt <= 16'd0;
	end
	else if(!db15_disable) begin
		if(db15_disable_cnt < DB15_DISABLE_DEBOUNCE) db15_disable_cnt <= db15_disable_cnt + 1'b1;
		else                                        db15_disable <= 1'b1;
	end
	if(db15_disable && ~saturn_any && ~db9md_ena && ~db15_disable_pins_low) begin
		if(db15_recover_cnt < DB15_RECOVER_DELAY) db15_recover_cnt <= db15_recover_cnt + 1'b1;
		else begin
			db15_disable <= 1'b0;
			db15_recover_cnt <= 20'd0;
		end
	end
	else db15_recover_cnt <= 20'd0;
	if(JOYDB9MD_1[2] || JOYDB15_1[2]) db9_1p_ena <= 1'b1;
	if(~JOYDB9MD_1[2] && JOYDB9MD_2[2] || JOYDB15_2[2]) db9_2p_ena <= 1'b1; //Se niega el del player 1 por si no hay Splitter que no se duplique

	// Saturn autodetection: idle → settle → probe → settle → probe → idle (timeout)
	// Settle floats all pins for IO[0]/IO[1] recovery from DB15/DB9MD overdrive.
	// Probe uses the Saturn module with push-pull S0/S1/SPLIT (same as boot).
	// After 2 probe cycles without detection → timeout → idle (DB15 works).
	// JOY_DATA/JOY_MDIN gated during all saturn phases (saturn_any).
	if (saturn_active) begin
		// Saturn pad active: check for disconnect (debounced by module's shift register)
		if (~JOYDBSATURN_1_VALID & ~JOYDBSATURN_2_VALID) begin
			saturn_active <= 1'b0;
			db9_1p_ena <= 1'b1; // a controller was used, enable DB15/DB9MD output
			db15_disable <= 1'b0; // clear in case Saturn D3 falsely latched it during idle
			// Wipe any glitch-latched DB9MD mode and reset debounce: post-Saturn
			// detection starts from a clean slate so a stray IO[7] dip during
			// saturn_active doesn't leave us stuck in DB9MD on disconnect.
			db9md_ena <= 1'b0;
			reset_db9_debounce;
			db15_arm_delay_cnt <= DB15_ARM_DELAY;
		end
		saturn_probe_cnt <= 20'd0;
		saturn_settle <= 1'b0;
		saturn_cycle_cnt <= 2'd0;
	end
	else if (saturn_probe) begin
		// Probing: check for Saturn detection every cycle
		if (JOYDBSATURN_1_VALID | JOYDBSATURN_2_VALID) begin
			saturn_active <= 1'b1;
			saturn_probe <= 1'b0;
			saturn_probe_cnt <= 20'd0;
		end
		// DB9MD detected during probe: exit to idle
		else if (db9md_ena) begin
			saturn_probe <= 1'b0;
			saturn_probe_cnt <= 20'd0;
			saturn_cycle_cnt <= 2'd0;
		end
		// After ~5ms, enter settle for IO recovery before next probe
		else if (saturn_probe_cnt < 20'd499999) begin
			saturn_probe_cnt <= saturn_probe_cnt + 1'd1;
		end
		else begin
			saturn_probe <= 1'b0;
			saturn_probe_cnt <= 20'd0;
			saturn_settle <= 1'b1;
		end
	end
	else if (saturn_settle) begin
		// Settle (~10ms): all pins float for IO[0]/IO[1] recovery
		if (saturn_probe_cnt < 20'd999999) begin
			saturn_probe_cnt <= saturn_probe_cnt + 1'd1;
		end
		else begin
			saturn_settle <= 1'b0;
			saturn_probe_cnt <= 20'd0;
			if (db9md_ena) begin
				saturn_cycle_cnt <= 2'd0;
			end
			else if (saturn_cycle_cnt < 2'd1) begin
				// Continue probing (2 settle+probe cycles ≈ 30ms)
				saturn_probe <= 1'b1;
				saturn_cycle_cnt <= saturn_cycle_cnt + 1'd1;
			end
			else begin
				// Timeout: no Saturn found → idle
				saturn_cycle_cnt <= 2'd0;
			end
		end
	end
	else if (~db9md_ena & db15_idle) begin
		// Idle: wait ~10ms (DB15 captures real data) then enter settle to
		// check for Saturn presence. If user presses a DB15 button,
		// db15_idle drops and we stay here.
		if (saturn_probe_cnt < 20'd999999) begin
			saturn_probe_cnt <= saturn_probe_cnt + 1'd1;
		end else begin
			saturn_probe_cnt <= 20'd0;
			saturn_settle <= 1'b1;
		end
	end
	else begin
		saturn_probe_cnt <= 20'd0;
	end

	// MT32-pi present: hold every detector at reset (last assignment wins), so
	// JOY_DB1/2, joy_raw and USER_OSD stay 0 and the I2S path is never muted.
	// On unplug the FSM restarts from idle.
	if (mt32_present) begin
		saturn_active    <= 1'b0;
		saturn_probe     <= 1'b0;
		saturn_settle    <= 1'b0;
		saturn_probe_cnt <= 20'd0;
		saturn_cycle_cnt <= 2'd0;
		db9md_ena        <= 1'b0;
		db15_disable     <= 1'b0;
		db9_1p_ena       <= 1'b0;
		db9_2p_ena       <= 1'b0;
		reset_db9_debounce;
	end
 end

// Saturn SINGLE mux: pick whichever side has a valid pad (P1 preferred).
// JOY_DB2 only carries P2 when both sides are valid — otherwise the lone pad
// already drives JOY_DB1 via SINGLE and would duplicate onto JOY_DB2.
wire [15:0] JOYDBSATURN_SINGLE = JOYDBSATURN_1_VALID ? JOYDBSATURN_1 : JOYDBSATURN_2_VALID ? JOYDBSATURN_2 : 16'h0000;
wire        JOYDBSATURN_BOTH   = JOYDBSATURN_1_VALID & JOYDBSATURN_2_VALID;

wire [15:0] JOY_DB1 = saturn_active ? JOYDBSATURN_SINGLE :
                      (db9_1p_ena | db9_2p_ena) ? (db9md_ena ? JOYDB9MD_1 : ~db15_disable ? JOYDB15_1 : 16'd0) : 16'd0;
wire [15:0] JOY_DB2 = saturn_active ? (JOYDBSATURN_BOTH ? JOYDBSATURN_2 : 16'h0000) :
                      (db9_1p_ena | db9_2p_ena) ? (db9md_ena ? JOYDB9MD_2 : ~db15_disable ? JOYDB15_2 : 16'd0) : 16'd0;

reg [15:0] JOYDB9MD_1,JOYDB9MD_2;
joy_db9md joy_db9md
(
  .clk       ( CLK_JOY    ), //40-50MHz
  .joy_split ( JOY_SPLIT  ),
  .joy_mdsel ( JOY_MDSEL  ),
  .joy_in    ( JOY_MDIN   ),
  .joystick1 ( JOYDB9MD_1 ),
  .joystick2 ( JOYDB9MD_2 )
);

reg [15:0] JOYDB15_1,JOYDB15_2;
joy_db15 joy_db15
(
  .clk       ( CLK_JOY   ), //48MHz
  .JOY_CLK   ( JOY_CLK   ),
  .JOY_DATA  ( JOY_DATA  ),
  .JOY_LOAD  ( JOY_LOAD  ),
  .joystick1 ( JOYDB15_1 ),
  .joystick2 ( JOYDB15_2 )
);

// Saturn DB9 helper: always scans both sides of the 2P splitter
reg [15:0] JOYDBSATURN_1,JOYDBSATURN_2;
joy_db9saturn joy_db9saturn
(
  .clk       ( CLK_JOY             ), //40-50MHz
  .joy_in    ( JOY_SATURN_IN       ),
  .joy_s0    ( JOY_SAT_S0          ),
  .joy_s1    ( JOY_SAT_S1          ),
  .joy_split ( JOY_SPLIT_SAT       ),
  .joy_p1_valid ( JOYDBSATURN_1_VALID ),
  .joy_p2_valid ( JOYDBSATURN_2_VALID ),
  .joystick1 ( JOYDBSATURN_1       ),
  .joystick2 ( JOYDBSATURN_2       )
);
// [MiSTer-DB9 END]

assign ADC_BUS  = 'Z;
assign {UART_RTS, UART_DTR} = 0;
assign {SD_SCK, SD_MOSI, SD_CS} = 'Z;

assign DDRAM_CLK = clk_sys;
assign CE_PIXEL  = ce_pix;

assign VGA_SL = 0;
assign VGA_F1 = 0;
assign VIDEO_ARX = 0;
assign VIDEO_ARY = 0;
assign VGA_SCALER= 0;
assign VGA_DISABLE = 0;

assign AUDIO_MIX = 0;
assign HDMI_FREEZE = 0;
assign HDMI_BLACKOUT = 0;
assign HDMI_BOB_DEINT = 0;

assign LED_DISK = 0;
assign LED_POWER[1]= 1;
assign BUTTONS = 0;

reg  [26:0] act_cnt;
always @(posedge clk_sys) act_cnt <= act_cnt + 1'd1; 
assign LED_USER    = FB ? led[0] : act_cnt[26]  ? act_cnt[25:18]  > act_cnt[7:0]  : act_cnt[25:18]  <= act_cnt[7:0];

wire [26:0] act_cnt2 = {~act_cnt[26],act_cnt[25:0]};
assign LED_POWER[0]= FB ? led[2] : act_cnt2[26] ? act_cnt2[25:18] > act_cnt2[7:0] : act_cnt2[25:18] <= act_cnt2[7:0];


`include "build_id.v" 
localparam CONF_STR = {
	"MENU;UART31250,MIDI;",
	"-;",
	"V,v",`BUILD_DATE 
};

wire forced_scandoubler;
wire [31:0] status;

hps_io #(.CONF_STR(CONF_STR)) hps_io
(
	.clk_sys(clk_sys),
	.HPS_BUS(HPS_BUS),
	.forced_scandoubler(forced_scandoubler),
// [MiSTer-DB9 BEGIN] - DB9/SNAC8 support: joy_raw OSD navigation
	.joy_raw({joy_raw_mode, JOY_DB1[13:0] | JOY_DB2[13:0]}),
// [MiSTer-DB9 END]
	.status(status),
	.status_menumask(cfg)
);

////////////////////   CLOCKS   ///////////////////
wire locked, clk_sys;
pll pll
(
	.refclk(CLK_50M),
	.rst(0),
	.outclk_0(clk_sys),
	.locked(locked)
);

assign CLK_VIDEO = clk_sys;

/////////////////////   SDRAM   ///////////////////
//
// Helper functionality:
//    SDRAM and DDR3 RAM are being cleared while this core is working.
//    some cores behave incorrectly if started with non-clean RAM.

sdram sdr
(
	.*,
	.init(~locked),
	.clk(clk_sys),
	.addr(sdram_addr),
	.wtbt(3),
	.dout(sdram_dout),
	.din(sdram_din),
	.rd(sdram_rd),
	.we(sdram_we),
	.ready(sdram_ready)
);

reg  [26:0] sdram_addr;
wire        sdram_ready;
wire [15:0] sdram_dout;
reg  [15:0] sdram_din;
reg         sdram_we;
reg         sdram_rd;
reg  [15:0] cfg = 0;

always @(posedge clk_sys) begin
	reg [4:0] state = 0;

	sdram_rd <= 0;
	sdram_we <= 0;

	if(RESET) begin
		state <= 0;
		cfg <= 0;
	end
	else begin
		case(state)
			0: if(sdram_ready) begin
					cfg <= 0;
					state      <= state+1'd1;
				end
			1: begin
					sdram_addr <= 'h4000000;
					sdram_din  <= 3128;
					sdram_we   <= 1;
					state      <= state+1'd1;
				end
			2: state <= state+1'd1;
			3: if(sdram_ready) begin
					sdram_addr <= 'h2000000;
					sdram_din  <= 2064;
					sdram_we   <= 1;
					state      <= state+1'd1;
				end
			4: state <= state+1'd1;
			5: if(sdram_ready) begin
					sdram_addr <= 'h0000000;
					sdram_din  <= 1032;
					sdram_we   <= 1;
					state      <= state+1'd1;
				end
			6: state <= state+1'd1;
			7: if(sdram_ready) begin
					sdram_addr <= 'h1000000;
					sdram_din  <= 12345;
					sdram_we   <= 1;
					state      <= state+1'd1;
				end
			8: state <= state+1'd1;
			9: if(sdram_ready) begin
					sdram_addr <= 'h4000000;
					sdram_rd   <= 1;
					state      <= state+1'd1;
				end
			10: state <= state+1'd1;
			11: if(sdram_ready) begin
					cfg[2]     <= (sdram_dout == 3128);
					sdram_addr <= 'h2000000;
					sdram_rd   <= 1;
					state      <= state+1'd1;
				end
			12: state <= state+1'd1;
			13: if(sdram_ready) begin
					cfg[1]     <= (sdram_dout == 2064);
					sdram_addr <= 'h0000000;
					sdram_rd   <= 1;
					state      <= state+1'd1;
				end
			14: state <= state+1'd1;
			15: if(sdram_ready) begin
					cfg[0]     <= (sdram_dout == 1032);
					cfg[15]    <= 1;
					state      <= state+1'd1;
				end
			16: begin
					sdram_addr <= addr[24:0];
					sdram_din  <= 0;
					sdram_we   <= we;
				end
		endcase
	end
end

reg         fb_own = 0;
wire        ddr_pause = FB | fb_own;
wire [28:0] clr_addr, fb_addr;
wire  [7:0] clr_burst, clr_be, fb_burst;
wire        clr_rd, clr_we, fb_rd, fb_idle;

ddram ddr
(
	.*,
	.reset(RESET),
	.DDRAM_BURSTCNT(clr_burst),
	.DDRAM_ADDR(clr_addr),
	.DDRAM_RD(clr_rd),
	.DDRAM_BE(clr_be),
	.DDRAM_WE(clr_we),
	.we(we & ~ddr_pause),
   .dout(),
   .din(0),
   .rd(0),
   .ready()
);

reg        we;
reg [28:0] addr = 0;

always @(posedge clk_sys) begin
	reg [4:0] cnt = 9;

	if(~RESET & cfg[15] & ~ddr_pause) begin
		cnt <= cnt + 1'b1;
		we <= &cnt;
		if(cnt == 8) addr <= addr + 1'd1;
	end
end

always @(posedge clk_sys) begin
	reg fb_req;

	fb_req <= FB;
	if(fb_req & ~clr_we) fb_own <= 1;
	else if(~fb_req & fb_idle) fb_own <= 0;
end

assign DDRAM_ADDR     = fb_own ? fb_addr  : clr_addr;
assign DDRAM_BURSTCNT = fb_own ? fb_burst : clr_burst;
assign DDRAM_RD       = fb_own ? fb_rd    : clr_rd;
assign DDRAM_WE       = fb_own ? 1'b0     : clr_we;
assign DDRAM_BE       = fb_own ? 8'hFF    : clr_be;

////////////////////////////  MT32pi  ////////////////////////////////// 

//
// Pin | USB Name | Signal
// ----+----------+--------------
// 0   | D+       | I/O I2C_SDA / RX (midi in)
// 1   | D-       | O   TX (midi out)
// 2   | TX-      | I   I2S_WS (1 == right)
// 3   | GND_d    | I   I2C_SCL
// 4   | RX+      | I   I2S_BCLK
// 5   | RX-      | I   I2S_DAT
// 6   | TX+      | -   none
//

reg [15:0] mt32_i2s_r, mt32_i2s_l;
wire midi_rx;

// [MiSTer-DB9 BEGIN] - Mute when DB9/Saturn owns USER pins. Saturn S0/S1 and
// DB9MD SPLIT can be misread by the MT32-pi I2S decoder as i2s_bclk. Always-free:
// both arms are unconditional in menu.sv (Saturn FSM is ungated here per the
// boot-core exception, DB9MD is always-free baseline).
wire mt32_i2s_mute = saturn_any | db9md_ena;
assign AUDIO_L = mt32_i2s_mute ? 16'd0 : mt32_i2s_l;
assign AUDIO_R = mt32_i2s_mute ? 16'd0 : mt32_i2s_r;
// [MiSTer-DB9 END]
assign AUDIO_S = 1;

// [MiSTer-DB9 BEGIN] - DB9/SNAC8 support
//assign USER_OUT[0]   = 1;
//assign USER_OUT[1]   = UART_RXD;
//assign USER_OUT[6:2] = '1;
// [MiSTer-DB9 END]
assign UART_TXD      = midi_rx;


//
// crossed/straight cable selection
//

generate
genvar i;
for(i = 0; i<2; i++) begin : clk_rate
	wire clk_in = i ? USER_IN[6] : USER_IN[4];
	reg [4:0] cnt;
	always @(posedge CLK_AUDIO) begin : clkr
		reg       clk_sr, clk, old_clk;
		reg [4:0] cnt_tmp;

		clk_sr <= clk_in;
		if (clk_sr == clk_in) clk <= clk_sr;

		if(~&cnt_tmp) cnt_tmp <= cnt_tmp + 1'd1;
		else cnt <= '1;

		old_clk <= clk;
		if(~old_clk & clk) begin
			cnt <= cnt_tmp;
			cnt_tmp <= 0;
		end
	end
end

reg crossed;
always @(posedge CLK_AUDIO) crossed <= (clk_rate[0].cnt <= clk_rate[1].cnt);
endgenerate

// [MiSTer-DB9 BEGIN] - MT32-pi presence detector for the DB9 lockout.
// The menu has no mt32_disable/mt32_use to gate on, so detect the RPi from its
// I2S bit clock (1-3 MHz) on USER_IN[4]/[6]: clk_rate cnt stays below 31 only
// while edges arrive faster than ~1.26 us. No pad or FPGA-driven DB9 strobe
// toggles that fast. 1 ms of continuous BCLK arms a ~100 ms hold.
reg [14:0] mt32_bclk_cnt = 0;
reg [21:0] mt32_hold = 0;
reg        mt32_present_a = 0;
always @(posedge CLK_AUDIO) begin
	if (~&clk_rate[0].cnt | ~&clk_rate[1].cnt) begin
		if (mt32_bclk_cnt != 15'd24575) mt32_bclk_cnt <= mt32_bclk_cnt + 1'd1;
	end
	else mt32_bclk_cnt <= 0;

	if (mt32_bclk_cnt == 15'd24575) mt32_hold <= 22'd2457599; // ~100 ms at 24.576 MHz
	else if (|mt32_hold)              mt32_hold <= mt32_hold - 1'd1;

	mt32_present_a <= |mt32_hold;
end

reg [1:0] mt32_present_s = 0;
always @(posedge clk_sys) mt32_present_s <= {mt32_present_s[0], mt32_present_a};
assign mt32_present = mt32_present_s[1];
// [MiSTer-DB9 END]

wire   i2s_ws   = crossed ? USER_IN[2] : USER_IN[5];
wire   i2s_data = crossed ? USER_IN[5] : USER_IN[2];
wire   i2s_bclk = crossed ? USER_IN[4] : USER_IN[6];
assign midi_rx  = crossed ? USER_IN[6] : USER_IN[4];

always @(posedge CLK_AUDIO) begin : i2s_proc
	reg [15:0] i2s_buf = 0;
	reg  [4:0] i2s_cnt = 0;
	reg        clk_sr;
	reg        i2s_clk = 0;
	reg        old_clk, old_ws;
	reg        i2s_next = 0;

	// Debounce clock
	clk_sr <= i2s_bclk;
	if (clk_sr == i2s_bclk) i2s_clk <= clk_sr;

	// Latch data and ws on rising edge
	old_clk <= i2s_clk;
	if (i2s_clk && ~old_clk) begin

		if (~i2s_cnt[4]) begin
			i2s_cnt <= i2s_cnt + 1'd1;
			i2s_buf[~i2s_cnt[3:0]] <= i2s_data;
		end

		// Word Select will change 1 clock before the new word starts
		old_ws <= i2s_ws;
		if (old_ws != i2s_ws) i2s_next <= 1;
	end

	if (i2s_next) begin
		i2s_next <= 0;
		i2s_cnt <= 0;
		i2s_buf <= 0;

		if (i2s_ws) mt32_i2s_l <= i2s_buf;
		else        mt32_i2s_r <= i2s_buf;
	end
	
	// [MiSTer-DB9 BEGIN] - Clear while DB9/Saturn owns USER pins so bogus
	// I2S edge/data state cannot survive into idle.
	if (RESET | mt32_i2s_mute) begin
	// [MiSTer-DB9 END]
		clk_sr     <= 0;
		i2s_clk    <= 0;
		old_clk    <= 0;
		old_ws     <= 0;
		i2s_next   <= 0;
		i2s_cnt    <= 0;
		i2s_buf    <= 0;
		mt32_i2s_l <= 0;
		mt32_i2s_r <= 0;
	end
end

/////////////////////   VIDEO   ///////////////////

localparam lfsr_n = 63;

wire PAL = status[4];
wire FB  = status[5];
wire [2:0] led = status[8:6];

reg   [9:0] hc;
reg   [9:0] vc;
reg   [9:0] vvc;

reg  [lfsr_n:0] rnd_reg;
wire [lfsr_n:0] rnd;

wire  [5:0] rnd_c = {rnd_reg[0],rnd_reg[1],rnd_reg[2],rnd_reg[2],rnd_reg[2],rnd_reg[2]};

lfsr #(lfsr_n) random(rnd);

reg [2:0] ce_cnt;

always @(posedge CLK_VIDEO) begin
	ce_cnt <= ce_cnt + 1'd1;
	ce_pix <= forced_scandoubler ? ~|ce_cnt[1:0] : ~|ce_cnt;

	if(ce_pix) begin
		if(hc == (PAL ? 799 : 793)) begin
			hc <= 0;
			if(vc == (PAL ? (forced_scandoubler ? 623 : 311) : (forced_scandoubler ? 523 : 261))) begin 
				vc <= 0;
				vvc <= vvc + 9'd6;
			end else begin
				vc <= vc + 1'd1;
			end
		end else begin
			hc <= hc + 1'd1;
		end

		rnd_reg <= rnd;
	end
end

reg HBlank;
reg HSync;
reg VBlank;
reg VSync;

reg ce_pix;
always @(posedge CLK_VIDEO) begin
	if (hc == 640) HBlank <= 1;
		else if (hc == 0) HBlank <= 0;

	if (hc == 672) begin
		HSync <= 1;

		if(PAL) begin
			if(vc == (forced_scandoubler ? 582 : 291)) VSync <= 1;
				else if (vc == (forced_scandoubler ? 588 : 294)) VSync <= 0;

			if(vc == (forced_scandoubler ? 576 : 288)) VBlank <= 1;
				else if (vc == 0) VBlank <= 0;
		end
		else begin
			if(vc == (forced_scandoubler ? 486 : 243)) VSync <= 1;
				else if (vc == (forced_scandoubler ? 492 : 246)) VSync <= 0;

			if(vc == (forced_scandoubler ? 480 : 240)) VBlank <= 1;
				else if (vc == 0) VBlank <= 0;
		end
	end
	
	if (hc == 736) HSync <= 0;
end

reg  [7:0] cos_out;
wire [5:0] cos_g = cos_out[7:3]+6'd32;
cos cos(vvc + {vc>>forced_scandoubler, 2'b00}, cos_out);

wire [7:0] comp_v = (cos_g >= rnd_c) ? {cos_g - rnd_c, 2'b00} : 8'd0;

wire [23:0] fb_rgb;
wire        fb_active;

console_out console_out
(
	.clk_sys(clk_sys),
	.ddr_grant(fb_own),
	.ddr_addr(fb_addr),
	.ddr_burst(fb_burst),
	.ddr_rd(fb_rd),
	.ddr_busy(DDRAM_BUSY),
	.ddr_dout(DDRAM_DOUT),
	.ddr_dout_ready(DDRAM_DOUT_READY),
	.ddr_idle(fb_idle),

	.fb_fmt(LFB_FMT),
	.fb_base(LFB_BASE),
	.fb_width(LFB_WIDTH),
	.fb_height(LFB_HEIGHT),
	.fb_stride(LFB_STRIDE),

	.clk_vid(CLK_VIDEO),
	.ce_pix(ce_pix),
	.show(FB),
	.hc(hc),
	.vc(vc),
	.height(PAL ? (forced_scandoubler ? 10'd576 : 10'd288) : (forced_scandoubler ? 10'd480 : 10'd240)),
	.rgb(fb_rgb),
	.active(fb_active)
);

reg [2:0] sync;
always @(posedge CLK_VIDEO) sync <= {~(HBlank | VBlank), HSync, VSync};

assign VGA_DE  = sync[2];
assign VGA_HS  = sync[1];
assign VGA_VS  = sync[0];
assign VGA_R   = fb_active ? fb_rgb[23:16] : comp_v;
assign VGA_G   = fb_active ? fb_rgb[15:8]  : comp_v;
assign VGA_B   = fb_active ? fb_rgb[7:0]   : comp_v;

endmodule
