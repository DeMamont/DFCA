----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 01.11.2026 15:37:09
-- Design Name: 
-- Module Name: alu - Behavioral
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

entity alu is
  Port ( 
  opcode : in STD_LOGIC_VECTOR(2 downto 0);
  op_a : in STD_LOGIC_VECTOR(7 downto 0);
  op_b : in STD_LOGIC_VECTOR(7 downto 0);
  
  alu_out : out STD_LOGIC_VECTOR(7 downto 0)
  );
end alu;

architecture Behavioral of alu is
begin
process(opcode, op_a, op_b)
variable mul_res : signed(15 downto 0);
begin
    alu_out <= (others => '0');
    case opcode is
        when "000" =>
            alu_out <= op_a;
        when "001" =>
            alu_out <= STD_LOGIC_VECTOR(signed(op_a) + signed(op_b));
        when "010" =>
            alu_out <= STD_LOGIC_VECTOR(signed(op_a) - signed(op_b));
        when "011" =>
            mul_res := signed(op_a) * signed(op_b);
            alu_out <= STD_LOGIC_VECTOR(mul_res(7 downto 0));
        when "100" =>
            alu_out <= NOT(op_a);
        when others =>
            alu_out <= (others => '0');
    end case;
end process;
end Behavioral;
