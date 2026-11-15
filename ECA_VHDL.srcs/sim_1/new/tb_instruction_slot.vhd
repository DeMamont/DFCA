----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 29.10.2026 14:51:25
-- Design Name: 
-- Module Name: tb_instruction_slot - Sim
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

entity tb_instruction_slot is
--  Port ( );
end tb_instruction_slot;

architecture Sim of tb_instruction_slot is

component instruction_slot
        Port ( 
            clk : in  STD_LOGIC;
            rst : in  STD_LOGIC;
            
            cfg_wr : in  STD_LOGIC;
            cfg_dst : in  STD_LOGIC_VECTOR(1 downto 0);
            cfg_opcode : in  STD_LOGIC_VECTOR(2 downto 0);
            cfg_p_a : in  STD_LOGIC;
            cfg_p_b : in  STD_LOGIC;
            cfg_out_slot : in  STD_LOGIC_VECTOR(1 downto 0);
            cfg_out_arg : in  STD_LOGIC;
            cfg_is_last : in  STD_LOGIC;
            
            token_wr : in  STD_LOGIC;
            token_dst : in  STD_LOGIC_VECTOR(1 downto 0);
            token_arg : in  STD_LOGIC;
            token_data : in  STD_LOGIC_VECTOR(7 downto 0);
            
            MY_ID : in  STD_LOGIC_VECTOR(1 downto 0);
            
            fire_ack : in  STD_LOGIC;
            
            ready : out STD_LOGIC;
            opcode_out : out STD_LOGIC_VECTOR(2 downto 0);
            op_a_out : out STD_LOGIC_VECTOR(7 downto 0);
            op_b_out : out STD_LOGIC_VECTOR(7 downto 0);
            dest_slot_out : out STD_LOGIC_VECTOR(1 downto 0);
            dest_arg_out : out STD_LOGIC;
            is_last_out : out STD_LOGIC
        );
    end component;

    constant CLK_PERIOD : time := 10 ns;

    signal clk : STD_LOGIC := '0';
    signal rst : STD_LOGIC := '0';
    
    signal cfg_wr : STD_LOGIC := '0';
    signal cfg_dst : STD_LOGIC_VECTOR(1 downto 0) := "00";
    signal cfg_opcode : STD_LOGIC_VECTOR(2 downto 0) := "000";
    signal cfg_p_a : STD_LOGIC := '0';
    signal cfg_p_b : STD_LOGIC := '0';
    signal cfg_out_slot : STD_LOGIC_VECTOR(1 downto 0) := "00";
    signal cfg_out_arg : STD_LOGIC := '0';
    signal cfg_is_last : STD_LOGIC := '0';
    
    signal token_wr : STD_LOGIC := '0';
    signal token_dst : STD_LOGIC_VECTOR(1 downto 0) := "00";
    signal token_arg : STD_LOGIC := '0';
    signal token_data : STD_LOGIC_VECTOR(7 downto 0) := (others => '0');
    
    signal MY_ID : STD_LOGIC_VECTOR(1 downto 0) := "01"; -- Тестируем слот с ID = "01"
    signal fire_ack : STD_LOGIC := '0';

    signal ready : STD_LOGIC;
    signal opcode_out : STD_LOGIC_VECTOR(2 downto 0);
    signal op_a_out : STD_LOGIC_VECTOR(7 downto 0);
    signal op_b_out : STD_LOGIC_VECTOR(7 downto 0);
    signal dest_slot_out : STD_LOGIC_VECTOR(1 downto 0);
    signal dest_arg_out : STD_LOGIC;
    signal is_last_out : STD_LOGIC;

begin

    uut: instruction_slot
        port map (
            clk => clk,
            rst => rst,
            cfg_wr => cfg_wr,
            cfg_dst => cfg_dst,
            cfg_opcode => cfg_opcode,
            cfg_p_a => cfg_p_a,
            cfg_p_b => cfg_p_b,
            cfg_out_slot => cfg_out_slot,
            cfg_out_arg => cfg_out_arg,
            cfg_is_last => cfg_is_last,
            token_wr => token_wr,
            token_dst => token_dst,
            token_arg => token_arg,
            token_data => token_data,
            MY_ID => MY_ID,
            fire_ack => fire_ack,
            ready => ready,
            opcode_out => opcode_out,
            op_a_out => op_a_out,
            op_b_out => op_b_out,
            dest_slot_out => dest_slot_out,
            dest_arg_out => dest_arg_out,
            is_last_out => is_last_out
        );

    clk_process: process
    begin
        clk <= '0';
        wait for CLK_PERIOD / 2;
        clk <= '1';
        wait for CLK_PERIOD / 2;
    end process;

    stim_proc: process
    begin
        -----------------------------------------------------------------------
        -- 1: rst = '1'
        -----------------------------------------------------------------------
        rst <= '1';
        wait for CLK_PERIOD * 2;
        rst <= '0';
        wait for CLK_PERIOD;

        assert (ready = '0' and opcode_out = "000")
            report "FAIL Test 1: Reset failed" severity error;

        -----------------------------------------------------------------------
        -- 2: cfg_dst = "10", а MY_ID = "01"
        -----------------------------------------------------------------------
        cfg_wr <= '1';
        cfg_dst <= "10";
        cfg_opcode <= "111";
        cfg_p_a <= '1';
        cfg_p_b <= '1';
        cfg_out_slot <= "11";
        cfg_out_arg <= '1';
        cfg_is_last <= '1';
        wait for CLK_PERIOD;

        assert (opcode_out = "000" and ready = '0')
            report "FAIL Test 2: Slot accepted foreign config" severity error;

        -----------------------------------------------------------------------
        -- 3: cfg_dst = "01"
        -----------------------------------------------------------------------
        cfg_dst <= "01";
        cfg_opcode <= "010";
        cfg_p_a <= '1';
        cfg_p_b <= '1';
        cfg_out_slot <= "10";
        cfg_out_arg <= '0';
        cfg_is_last <= '0';
        wait for CLK_PERIOD;

        cfg_wr <= '0';
        assert (opcode_out = "010" and dest_slot_out = "10" and ready = '0')
            report "FAIL Test 3: Own config failed" severity error;

        -----------------------------------------------------------------------
        -- 4: token_dst = "00"
        -----------------------------------------------------------------------
        token_wr <= '1';
        token_dst <= "00";
        token_arg <= '0';
        token_data <= x"FF";
        wait for CLK_PERIOD;

        assert (op_a_out = x"00" and ready = '0')
            report "FAIL Test 4: Slot accepted foreign token" severity error;

        -----------------------------------------------------------------------
        -- 5: A = 0x07 (token_dst = "01", arg = '0')
        -----------------------------------------------------------------------
        token_dst <= "01";
        token_arg <= '0';
        token_data <= x"07";
        wait for CLK_PERIOD;

        assert (op_a_out = x"07" and ready = '0')
            report "FAIL Test 5: Operand A load failed or premature ready" severity error;

        -----------------------------------------------------------------------
        -- 6: B = 0x09 (token_dst = "01", arg = '1')
        -----------------------------------------------------------------------
        token_dst <= "01";
        token_arg <= '1';
        token_data <= x"09";
        wait for CLK_PERIOD;

        token_wr <= '0';
        assert (op_b_out = x"09" and ready = '1')
            report "FAIL Test 6: Operand B load failed or ready did not assert" severity error;

        -----------------------------------------------------------------------
        -- 7: fire_ack = '1'
        -----------------------------------------------------------------------
        fire_ack <= '1';
        wait for CLK_PERIOD;

        fire_ack <= '0';
        assert (ready = '0')
            report "FAIL Test 7: fire_ack did not clear ready flag" severity error;

        -----------------------------------------------------------------------
        -- 8: p_a = '1', p_b = '0'
        -----------------------------------------------------------------------
        cfg_wr <= '1';
        cfg_dst <= "01";
        cfg_opcode <= "001";
        cfg_p_a <= '1';
        cfg_p_b <= '0';
        cfg_is_last<= '1';
        wait for CLK_PERIOD;
        cfg_wr <= '0';

        token_wr <= '1';
        token_dst <= "01";
        token_arg <= '0';
        token_data <= x"2A"; -- 42
        wait for CLK_PERIOD;
        token_wr <= '0';

        assert (op_a_out = x"2A" and ready = '1' and is_last_out = '1')
            report "FAIL Test 8: Single-operand firing failed" severity error;

        report "ALL INSTRUCTION_SLOT TESTS PASSED!" severity note;
        wait;
    end process;
end Sim;
