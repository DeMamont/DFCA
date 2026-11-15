----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 29.10.2026 14:02:19
-- Design Name: 
-- Module Name: instruction_slot - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: 
-- 
-- Dependencies: 
-- 
-- Revision:
-- Revision 0.01 - File Created
-- Additional Comments:
-- 
----------------------------------------------------------------------------------


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity instruction_slot is
  Port ( 
    clk : in STD_LOGIC;
    rst : in STD_LOGIC;
    
    cfg_wr : in STD_LOGIC;
    cfg_dst : in STD_LOGIC_VECTOR(1 downto 0);
    cfg_opcode : in STD_LOGIC_VECTOR(2 downto 0);
    cfg_p_a : in STD_LOGIC;
    cfg_p_b : in STD_LOGIC;
    cfg_out_slot : in STD_LOGIC_VECTOR(1 downto 0);
    cfg_out_arg : in STD_LOGIC;
    cfg_is_last : in STD_LOGIC;
    
    token_wr : in STD_LOGIC;
    token_dst : in STD_LOGIC_VECTOR(1 downto 0);
    token_arg : in STD_LOGIC;
    token_data : in STD_LOGIC_VECTOR(7 downto 0);
    
    MY_ID : in STD_LOGIC_VECTOR(1 downto 0);
    
    fire_ack : in STD_LOGIC;
    
    ready : out STD_LOGIC;
    opcode_out : out STD_LOGIC_VECTOR(2 downto 0);
    op_a_out : out STD_LOGIC_VECTOR( 7 downto 0);
    op_b_out : out STD_LOGIC_VECTOR(7 downto 0);
    dest_slot_out : out STD_LOGIC_VECTOR(1 downto 0);
    dest_arg_out : out STD_LOGIC;
    is_last_out : out STD_LOGIC
  );
end instruction_slot;

architecture Behavioral of instruction_slot is

    signal opcode : STD_LOGIC_VECTOR(2 downto 0) := "001";
    signal p_a : STD_LOGIC := '0';
    signal p_b : STD_LOGIC := '0';
    
    signal val_a : STD_LOGIC_VECTOR(7 downto 0) := (others => '0');
    signal val_b : STD_LOGIC_VECTOR(7 downto 0) := (others => '0');
    
    signal d_a : STD_LOGIC := '0';
    signal d_b : STD_LOGIC := '0';
    
    signal op_a_ready : STD_LOGIC;
    signal op_b_ready : STD_LOGIC;
    
    signal out_slot : STD_LOGIC_VECTOR(1 downto 0) := "00";
    signal out_arg : STD_LOGIC := '0';
    signal is_last : STD_LOGIC := '0';
    
begin
    op_a_ready <= (not p_a) or d_a;
    op_b_ready <= (not p_b) or d_b;
    ready <= op_a_ready and op_b_ready and (p_a or p_b);
    
    opcode_out <= opcode;
    op_a_out <= val_a;
    op_b_out <= val_b;
    
    dest_slot_out <= out_slot;
    dest_arg_out <= out_arg;
    is_last_out <= is_last;
    
    process(clk)
    begin
        if rising_edge(clk) then
            if rst = '1' then
                opcode <= (others => '0');
                p_a <= '0';
                d_a <= '0';
                p_b <= '0';
                d_b <= '0';
                val_a <= (others => '0');
                val_b <= (others => '0');
                out_slot <= "00";
                out_arg <= '0';
                is_last <= '0';
             else
                if cfg_wr = '1' and (cfg_dst = MY_ID) then
                    opcode <= cfg_opcode;
                    p_a <= cfg_p_a;
                    p_b <= cfg_p_b;
                    out_slot <= cfg_out_slot;
                    out_arg <= cfg_out_arg;
                    is_last <= cfg_is_last;
                end if;
                
                if token_wr = '1' and (token_dst = MY_ID) then
                    if token_arg = '0' and p_a = '1' then
                        val_a <= token_data;
                        d_a <= '1';
                    elsif token_arg = '1' and p_b = '1' then
                        val_b <= token_data;
                        d_b <= '1';
                    end if;
                end if;
             
             if fire_ack = '1' then
                d_a <= '0';
                d_b <= '0';
             end if;
          end if;
       end if;
    end process;

end Behavioral;
