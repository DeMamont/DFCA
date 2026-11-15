----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 12.11.2026 21:34:20
-- Design Name: 
-- Module Name: token_router - Behavioral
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
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity token_router is
    Port ( 
    ext_token_wr : in STD_LOGIC;
    ext_token_dst : in STD_LOGIC_VECTOR(1 downto 0);
    ext_token_arg : in STD_LOGIC;
    ext_token_data : in STD_LOGIC_VECTOR(7 downto 0);
    
    inst_valid : in STD_LOGIC;
    dst_slot : in STD_LOGIC_VECTOR(1 downto 0);
    dst_arg : in STD_LOGIC;
    is_last : in STD_LOGIC;
    
    alu_data : in STD_LOGIC_VECTOR(7 downto 0);
    
    mem_token_wr : out STD_LOGIC;
    mem_token_dst : out STD_LOGIC_VECTOR(1 downto 0);
    mem_token_arg : out STD_LOGIC;
    mem_token_data : out STD_LOGIC_VECTOR(7 downto 0);
    
    exec_ack : out STD_LOGIC;
    
    out_valid : out STD_LOGIC;
    out_data : out STD_LOGIC_VECTOR(7 downto 0)
    );
end token_router;

architecture Behavioral of token_router is
begin
process(ext_token_wr, ext_token_dst, ext_token_arg, ext_token_data, inst_valid, dst_slot, dst_arg, is_last, alu_data)
begin
exec_ack <= '0';
out_valid <= '0';
out_data <= (others => '0');
mem_token_wr <= '0';
mem_token_dst <= (others => '0');
mem_token_arg <= '0';
mem_token_data <= (others => '0');
    if inst_valid = '1' then
        exec_ack <= '1';
        if is_last = '0' then
            mem_token_wr <= '1';
            mem_token_dst <= dst_slot;
            mem_token_arg <= dst_arg;
            mem_token_data <= alu_data;
        elsif is_last = '1' then
            out_valid <= '1';
            out_data <= alu_data;
        end if;
    elsif inst_valid = '0' then 
        exec_ack <= '0';
        mem_token_wr <= ext_token_wr;
        mem_token_dst <= ext_token_dst;
        mem_token_arg <= ext_token_arg;
        mem_token_data <= ext_token_data;
    end if;
end process;
end Behavioral;
