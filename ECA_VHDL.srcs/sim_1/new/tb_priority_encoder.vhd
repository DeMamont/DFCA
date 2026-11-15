----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 23.10.2026 16:44:51
-- Design Name: 
-- Module Name: tb_priority_encoder - Sim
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

entity tb_priority_encoder is
--  Port ( );
end tb_priority_encoder;

architecture Sim of tb_priority_encoder is
    signal s_req : STD_LOGIC_VECTOR(3 downto 0) := "0000";
    signal s_valid : STD_LOGIC;
    signal s_grant_idx : STD_LOGIC_VECTOR(1 downto 0);
begin
    uut: entity work.priority_encoder
        port map (
            req => s_req,
            valid => s_valid,
            grant_idx => s_grant_idx
        );
        
    stim_proc: process
    begin
        s_req <= "0000";
        wait for 20 ns;
        
        s_req <= "0001";
        wait for 20 ns;
        
        s_req <= "0101";
        wait for 20 ns;
        
        s_req <= "0100";
        wait for 20 ns;
        
        wait;
    end process;
end Sim;
