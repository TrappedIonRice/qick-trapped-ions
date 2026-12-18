/*
TRANSLATE from tProc_v2 to different Signals Souorces.

// tProc-v2 OUT
// |-----------|-----------|-----------|-----------|-----------|-----------|	
// | 167..152  |  151..120 |  119..88  |   87..64  |   63..32  |   31..0   |	
// |-----------|-----------|-----------|-----------|-----------|-----------|	
// |    CONF   |    LENGTH |    GAIN   |    ENV    |    PHASE  |    FREQ   |	
// |    16-bit |    32-bit |    32-bit |    24-bit |    32-bit |    32-bit | 
// |-----------|-----------|-----------|-----------|-----------|-----------|	

MIXMUX16_MASK_SRC selects where the mixmux16 tone mask is taken from:
  0 : CONF[15:0]  (original behaviour; collides with a tmux, which uses CONF[15:8])
  1 : ENV[15:0]   (use when the mixmux16 sits behind an axis_tmux)
*/
module sg_translator # (
    OUT_TYPE = 0,          // (0:gen_v6, 1:int4_v1, 2:mux4_v1, 3:readout, 4:mixmux16)
    // Where the mixmux16 tone mask is read from. Build-time setting (fixed in synthesis).
    // Default 0 keeps the original behaviour, so older designs and their software are unaffected.
    // Set 1 on mixmux16 translators that sit behind an axis_tmux.
    MIXMUX16_MASK_SRC = 0, // (0:CONF[15:0], 1:ENV[15:0])
    // Pass the coarse-graining stretch S to the gen_v6 output, for axis_sg_int4_v2_cg.
    // Default 0 keeps the original output (those bits stay 0). Build-time setting.
    // S[15:0] comes from LENGTH[31:16], S[23:16] from ENV[23:16] (both unused by stock generators).
    GEN_V6_STRETCH = 0     // (0:off, 1:on)
) (
   // Reset and clock.
   input  wire aresetn  ,
   input  wire	aclk     ,
   // IN WAVE PORT
   input  wire [167:0]  s_axis_tdata         ,
   input  wire          s_axis_tvalid        ,
   output wire          s_axis_tready        ,
   // OUT DATA gen_v6 (SEL:0)   
   output wire [159:0]  m_gen_v6_axis_tdata  ,
   output wire          m_gen_v6_axis_tvalid ,
   input  wire          m_gen_v6_axis_tready ,
   // OUT DATA int4_v1 (SEL:1)   
   output wire [87:0]   m_int4_axis_tdata    ,
   output wire          m_int4_axis_tvalid   ,
   input  wire          m_int4_axis_tready   ,
   // OUT DATA mux4_v1 (SEL:2)   
   output wire [39:0]   m_mux4_axis_tdata    ,
   output wire          m_mux4_axis_tvalid   ,
   input  wire          m_mux4_axis_tready   ,
   // OUT DATA readout_v3 (SEL:3)   
   output wire [87:0]   m_readout_axis_tdata    ,
   output wire          m_readout_axis_tvalid   ,
   input  wire          m_readout_axis_tready   ,   
   // OUT DATA mixmux16_v1 (SEL:4)   
   output wire [47:0]   m_mixmux16_axis_tdata   ,
   output wire          m_mixmux16_axis_tvalid  ,
   input  wire          m_mixmux16_axis_tready    
);

// GET Data from tProc_v2
///////////////////////////////////////////////////////////////////////////////
wire [31:0] freq, phase, gain, nsamp ;
wire [23:0] addr ;
wire [15:0] conf ;   // tProc CONF field is 16 bits (was declared 24, upper 8 bits always 0)

wire [1:0] outsel ;
wire mode, stdysel, phrst;

// Declared explicitly: implicit nets caused 'undeclared symbol' warnings,
// and would silently create a new wire if a name were misspelled.
wire gen_v6_en, int4_en, mux4_en, readout_en, mixmux16_en;

assign conf    = s_axis_tdata[167:152] ;
assign nsamp   = s_axis_tdata[151:120] ;
assign gain	   = s_axis_tdata[119: 88] ;
assign addr	   = s_axis_tdata[ 87: 64] ;
assign phase   = s_axis_tdata[ 63: 32] ;
assign freq	   = s_axis_tdata[ 31:  0] ;

assign phrst	= conf[4]   ;
assign stdysel = conf[3]   ;
assign mode	   = conf[2]   ;
assign outsel  = conf[1:0] ;


assign gen_v6_en    = (OUT_TYPE == 0) ;
assign int4_en      = (OUT_TYPE == 1) ;
assign mux4_en      = (OUT_TYPE == 2) ;
assign readout_en   = (OUT_TYPE == 3) ;
assign mixmux16_en  = (OUT_TYPE == 4) ;

// OUTPUTS
// (1-bit constants written as 1'b0 to state the intended width)

///////////////////////////////////////////////////////////////////////////////
assign s_axis_tready =  ( gen_v6_en      ) ? m_gen_v6_axis_tready : (
                        ( int4_en        ) ? m_int4_axis_tready   : (
                        ( mux4_en        ) ? m_mux4_axis_tready   : (
                        ( readout_en     ) ? m_readout_axis_tready   : (
                        ( mixmux16_en    ) ? m_mixmux16_axis_tready   : 1'b0 ))));
///////////////////////////////////////////////////////////////////////////////


///////////////////////////////////////////////////////////////////////////////
// axis_signal_gen_v6 (also the command format of axis_sg_int4_v2:
// use OUT_TYPE = 0 for int4_v2 generators; OUT_TYPE = 1 is the old 16-bit int4_v1 format)
// |------------|-------|---------|------|------------|------------|------------|-----------|----------|----------|----------|---------|	
// | 159 .. 149 |   148 |     147 |  146 | 145 .. 144 | 143 .. 128 | 127 .. 112 | 111 .. 96 | 95 .. 80 | 79 .. 64 | 63 .. 32 | 31 .. 0 |	
// |------------|-------|---------|------|------------|------------|------------|-----------|----------|----------|----------|---------|	
// |       xxxx | phrst | stdysel | mode |     outsel |      nsamp |       xxxx |      gain |     xxxx |     addr |    phase |    freq |	
// |------------|-------|---------|------|------------|------------|------------|-----------|----------|----------|----------|---------|	
assign m_gen_v6_axis_tdata[159:149]  = 0            ;
assign m_gen_v6_axis_tdata[148]      = phrst        ;
assign m_gen_v6_axis_tdata[147]      = stdysel      ;
assign m_gen_v6_axis_tdata[146]      = mode         ;
assign m_gen_v6_axis_tdata[145:144]  = outsel       ;
assign m_gen_v6_axis_tdata[143:128]  = nsamp [15:0] ;
assign m_gen_v6_axis_tdata[127:112]  = (GEN_V6_STRETCH == 1) ? nsamp[31:16] : 16'd0 ;  // stretch S[15:0]
assign m_gen_v6_axis_tdata[111: 96]  = gain  [15:0] ;
assign m_gen_v6_axis_tdata[ 95: 88]  = 0            ;
assign m_gen_v6_axis_tdata[ 87: 80]  = (GEN_V6_STRETCH == 1) ? addr[23:16]  : 8'd0  ;  // stretch S[23:16]
assign m_gen_v6_axis_tdata[ 79: 64]  = addr  [15:0] ;
assign m_gen_v6_axis_tdata[ 63: 32]  = phase [31:0] ;
assign m_gen_v6_axis_tdata[ 31:  0]  = freq  [31:0] ;

assign m_gen_v6_axis_tvalid = gen_v6_en ? s_axis_tvalid : 1'b0 ;


///////////////////////////////////////////////////////////////////////////////
// axis_sg_int4_v1
// |-------|---------|------|----------|----------|----------|----------|----------|---------|	
// |   84  |   83    |   82 | 81 .. 80 | 79 .. 64 | 63 .. 48 | 47 .. 32 | 31 .. 16 | 15 .. 0 |	
// |-------|---------|------|----------|----------|----------|----------|----------|---------|	
// | phrst | stdysel | mode |   outsel |    nsamp |     gain |     addr |    phase |    freq |	
// | 1-bit | 1-bit   | 1-bit|   2-bit  |   16-bit |   16-bit |   16-bit |  16-bit  |   16-bit|	
// |-------|---------|------|----------|----------|----------|----------|----------|---------|	
assign m_int4_axis_tdata[87:85]  = 0            ;
assign m_int4_axis_tdata[84]     = phrst        ;
assign m_int4_axis_tdata[83]     = stdysel      ;
assign m_int4_axis_tdata[82]     = mode         ;
assign m_int4_axis_tdata[81:80]  = outsel       ;
assign m_int4_axis_tdata[79:64]  = nsamp [15:0] ;
assign m_int4_axis_tdata[63:48]  = gain  [15:0] ;
assign m_int4_axis_tdata[47:32]  = addr  [15:0] ;
assign m_int4_axis_tdata[31:16]  = phase [15:0] ;
assign m_int4_axis_tdata[15:0 ]  = freq  [15:0] ;

assign m_int4_axis_tvalid = int4_en ? s_axis_tvalid : 1'b0 ;

///////////////////////////////////////////////////////////////////////////////
// axis_sg_mux_4_v1	
// |----------|---------|	
// | 39 .. 32 | 31 .. 0 |	
// |----------|---------|	
// |     mask |   nsamp |	
// |----------|---------|	
assign m_mux4_axis_tdata[39:32]  = conf   [7: 0]   ;
assign m_mux4_axis_tdata[31:0]   = nsamp  [31:0]   ;

assign m_mux4_axis_tvalid = mux4_en ? s_axis_tvalid : 1'b0 ;

///////////////////////////////////////////////////////////////////////////////
// axis_readout_v3
// |----------|-------|------|----------|----------|----------|---------|
// | 87 .. 84 |    83 |   82 | 81 .. 80 | 79 .. 64 | 63 .. 32 | 31 .. 0 |
// |----------|-------|------|----------|----------|----------|---------|
// |     xxxx | phrst | mode |   outsel |    nsamp |    phase |    freq |
// |----------|-------|------|----------|----------|----------|---------|	
assign m_readout_axis_tdata[87:84]   = 0            ;
assign m_readout_axis_tdata[83]      = phrst        ;
assign m_readout_axis_tdata[82]      = mode         ;
assign m_readout_axis_tdata[81:80]   = outsel       ;
assign m_readout_axis_tdata[79:64 ]  = nsamp [15:0] ;
assign m_readout_axis_tdata[ 63: 32] = phase [31:0] ;
assign m_readout_axis_tdata[ 31:  0] = freq  [31:0] ;

assign m_readout_axis_tvalid = readout_en ? s_axis_tvalid : 1'b0 ;

///////////////////////////////////////////////////////////////////////////////
// axis_sg_mixmux16_v1
// |----------|----------|
// | 47 .. 32 | 31 .. 0  |   (column label corrected from 47 .. 16)
// |----------|----------|
// |    mask  |   nsamp  |
// |   16-bit |   32-bit |
// |----------|----------|
// Mask source: CONF[15:0] (MIXMUX16_MASK_SRC=0) or ENV[15:0] (MIXMUX16_MASK_SRC=1).
// An axis_tmux selects its output from CONF[15:8], which overlapped mask bits 8-15:
// tones 8-15 misrouted commands, and the tmux channel turned on tones.
// The ENV field is unused by mixmux16 (no envelope memory), so taking the mask
// from there separates the two. Resolved at build time: no extra logic.
wire [15:0] mixmux16_mask = (MIXMUX16_MASK_SRC == 1) ? addr[15:0] : conf[15:0] ;

assign m_mixmux16_axis_tdata[47:32]  = mixmux16_mask  ;
assign m_mixmux16_axis_tdata[31:0]   = nsamp  [31:0]  ;

assign m_mixmux16_axis_tvalid = mixmux16_en ? s_axis_tvalid : 1'b0 ;

endmodule