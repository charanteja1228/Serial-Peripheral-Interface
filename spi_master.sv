module spi_master(
  input logic clk,
  input logic reset_n,
  input logic start,
  input logic slave_sel,
  input logic [7:0]tx_data,
  input logic miso0,
  input logic miso1,
  
  output logic sclk,
  output logic mosi,
  output logic ss0,
  output logic ss1,
  output logic busy,
  output logic done,
  
  output logic [7:0]rx_data
  
);
  
  typedef enum logic [1:0] {
    
    IDLE,
    LOAD,
    SHIFT,
    FINISH
    
  } state_t;
  
  state_t state;
  logic sclk_reg;
  logic [7:0]tx_shift;
  logic [7:0]rx_shift;
  logic [7:0]rx_reg;
  logic [3:0]bit_cnt;
  logic [1:0]sclk_cnt;
  logic ss0_reg;
  logic ss1_reg;
  
  always_ff @(posedge clk) begin
    
    if(!reset_n) begin
      sclk_reg <= 0;
      sclk_cnt <= 0;
    end else if(state == SHIFT) begin
      if(sclk_cnt==1) begin
        sclk_reg <= ~sclk_reg;
        sclk_cnt <= 0;
      end else begin
        sclk_cnt <= sclk_cnt +1;
      end
    end else begin
      sclk_reg <=0;
      sclk_cnt <=0;
    end
    
  end
  
  
  always_ff @(posedge clk) begin
    
    
    if(!reset_n) begin
      state <= IDLE;
      ss0_reg <= 1;
      ss1_reg <= 1;
      busy    <= 0;
      done    <= 0;
      rx_reg  <= 0;
      
    end else begin
    
      case(state)
        IDLE: begin

          ss0_reg <= 1;
          ss1_reg <= 1;
          busy    <= 0;
          done    <= 0;
          if(start) begin state <= LOAD; end

        end //IDLE

        LOAD: begin        

          busy <= 1;
          done <= 0;
          if(slave_sel) begin
            ss0_reg <= 1;
            ss1_reg <= 0;
          end else begin
            ss0_reg <= 0;
            ss1_reg <= 1;
          end

          state <= SHIFT;

        end//LOAD

        SHIFT: begin

          busy <= 1;
          done <= 0;

          if(bit_cnt == 4'd8  && sclk_cnt == 2'd1 && sclk_reg) begin
            state <= FINISH;
          end

        end //SHIFT


        FINISH: begin

          busy <= 0;
          done <= 1;
          ss0_reg <= 1;
          ss1_reg <= 1;
          rx_reg  <= rx_shift;
          state <= IDLE;

        end //FINISH

        default: state <= IDLE;

      endcase
    end
    
  end
  
  
  
  always_ff @(posedge clk) begin
    
    if(!reset_n) begin
      tx_shift <= 0;
      rx_shift <= 0;
      bit_cnt  <= 0;
    end else if(state == LOAD) begin
      tx_shift <= tx_data;
      rx_shift <= 0;
      bit_cnt  <= 0;
    end else if(state == SHIFT) begin
      
      if(sclk_cnt == 2'd1) begin
        
        if(sclk_reg) begin
          if(bit_cnt <8) begin
            tx_shift <= tx_shift <<1;
          end
        end else begin
          if(bit_cnt <8) begin
            rx_shift <= { rx_shift[6:0], (slave_sel ? miso1 : miso0 ) };
            bit_cnt <= bit_cnt +1;
          end
        end
        
      end
      
    end

  end
  
  
  assign sclk = sclk_reg;
  assign mosi = tx_shift[7];
  assign ss0  = ss0_reg;
  assign ss1  = ss1_reg;
  assign rx_data =  rx_reg;
  
  
endmodule
