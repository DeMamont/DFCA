----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 01.11.2026 16:08:50
-- Design Name: 
-- Module Name: tb_alu - Sim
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

entity tb_alu is
--  Port ( );
end tb_alu;

architecture Sim of tb_alu is
    component alu
        Port ( 
            opcode  : in  STD_LOGIC_VECTOR(2 downto 0);
            op_a    : in  STD_LOGIC_VECTOR(7 downto 0);
            op_b    : in  STD_LOGIC_VECTOR(7 downto 0);
            alu_out : out STD_LOGIC_VECTOR(7 downto 0)
        );
    end component;

    signal opcode  : STD_LOGIC_VECTOR(2 downto 0) := "000";
    signal op_a    : STD_LOGIC_VECTOR(7 downto 0) := (others => '0');
    signal op_b    : STD_LOGIC_VECTOR(7 downto 0) := (others => '0');
    signal alu_out : STD_LOGIC_VECTOR(7 downto 0);

begin

    uut: alu
        port map (
            opcode  => opcode,
            op_a    => op_a,
            op_b    => op_b,
            alu_out => alu_out
        );

    stim_proc: process
    begin
        --1: PASS (op_a = 42)
        opcode <= "000";
        op_a   <= std_logic_vector(to_signed(42, 8));
        op_b   <= std_logic_vector(to_signed(0, 8));
        wait for 10 ns;

        --2: ADD (15 + 25 = 40)
        opcode <= "001";
        op_a   <= std_logic_vector(to_signed(15, 8));
        op_b   <= std_logic_vector(to_signed(25, 8));
        wait for 10 ns;

        --3: signed SUB (10 - 25 = -15)
        opcode <= "010";
        op_a   <= std_logic_vector(to_signed(10, 8));
        op_b   <= std_logic_vector(to_signed(25, 8));
        wait for 10 ns;

        --4: signed MUL (-4 * 5 = -20)
        opcode <= "011";
        op_a   <= std_logic_vector(to_signed(-4, 8));
        op_b   <= std_logic_vector(to_signed(5, 8));
        wait for 10 ns;

        --5: NOT (00001111 -> 11110000 = F0)
        opcode <= "100";
        op_a   <= "00001111";
        wait for 10 ns;

        wait;
    end process;
end Sim;
