----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 23.10.2026 16:32:06
-- Design Name: 
-- Module Name: priority_encoder - Behavioral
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

entity priority_encoder is
  Port (
   req  : in STD_LOGIC_VECTOR(3 downto 0);
   valid    : out STD_LOGIC;
   grant_idx    : out STD_LOGIC_VECTOR(1 downto 0)
    );
end priority_encoder;

architecture Behavioral of priority_encoder is
begin
    process(req)
    begin
        valid <= '1';
        grant_idx <= "00";
        
        if req(0) = '1' then
            grant_idx <= "00";
        elsif req(1) = '1' then
            grant_idx <= "01";
        elsif req(2) = '1' then
            grant_idx <= "10";
        elsif req(3) = '1' then
            grant_idx <= "11";
        else
            valid <= '0';
            grant_idx <= "00";
         end if;
    end process;
end Behavioral;
