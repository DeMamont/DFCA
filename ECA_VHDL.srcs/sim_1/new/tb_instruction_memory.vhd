----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 30.10.2026 18:54:46
-- Design Name: 
-- Module Name: tb_instruction_memory - Sim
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

entity tb_instruction_memory is
--  Port ( );
end tb_instruction_memory;

architecture Sim of tb_instruction_memory is
    component instruction_memory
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
            
            exec_ack : in  STD_LOGIC;

            inst_valid : out STD_LOGIC;
            selected_slot : out STD_LOGIC_VECTOR(1 downto 0);
            selected_opcode : out STD_LOGIC_VECTOR(2 downto 0);
            selected_op_a : out STD_LOGIC_VECTOR(7 downto 0);
            selected_op_b : out STD_LOGIC_VECTOR(7 downto 0);
            selected_dest_slot : out STD_LOGIC_VECTOR(1 downto 0);
            selected_dest_arg : out STD_LOGIC;
            selected_is_last : out STD_LOGIC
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
    
    signal exec_ack : STD_LOGIC := '0';

    signal inst_valid : STD_LOGIC;
    signal selected_slot : STD_LOGIC_VECTOR(1 downto 0);
    signal selected_opcode : STD_LOGIC_VECTOR(2 downto 0);
    signal selected_op_a : STD_LOGIC_VECTOR(7 downto 0);
    signal selected_op_b : STD_LOGIC_VECTOR(7 downto 0);
    signal selected_dest_slot : STD_LOGIC_VECTOR(1 downto 0);
    signal selected_dest_arg : STD_LOGIC;
    signal selected_is_last : STD_LOGIC;

begin

    uut: instruction_memory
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
            exec_ack => exec_ack,
            inst_valid => inst_valid,
            selected_slot => selected_slot,
            selected_opcode => selected_opcode,
            selected_op_a => selected_op_a,
            selected_op_b => selected_op_b,
            selected_dest_slot => selected_dest_slot,
            selected_dest_arg => selected_dest_arg,
            selected_is_last => selected_is_last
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
        -- 1. rst
        -----------------------------------------------------------------------
        rst <= '1';
        wait for CLK_PERIOD * 2;
        rst <= '0';
        wait for CLK_PERIOD;

        assert (inst_valid = '0')
            report "FAIL Test 1: inst_valid should be 0 after reset" severity error;

        -----------------------------------------------------------------------
        -- 2. 4 slots
        -----------------------------------------------------------------------
        cfg_wr <= '1';

        -- slot 0: ADD ("000"), 2 ops -> in slot 2, arg '0'
        cfg_dst <= "00"; cfg_opcode <= "000"; cfg_p_a <= '1'; cfg_p_b <= '1';
        cfg_out_slot <= "10"; cfg_out_arg <= '0'; cfg_is_last <= '0';
        wait for CLK_PERIOD;

        -- slot 1: SUB ("001"), 2 ops -> in slot 2, arg '1'
        cfg_dst <= "01"; cfg_opcode <= "001"; cfg_p_a <= '1'; cfg_p_b <= '1';
        cfg_out_slot <= "10"; cfg_out_arg <= '1'; cfg_is_last <= '0';
        wait for CLK_PERIOD;

        -- slot 2: MUL ("010"), 2 ops -> in slot 3, arg '0'
        cfg_dst <= "10"; cfg_opcode <= "010"; cfg_p_a <= '1'; cfg_p_b <= '1';
        cfg_out_slot <= "11"; cfg_out_arg <= '0'; cfg_is_last <= '0';
        wait for CLK_PERIOD;

        -- slot 3: MUL ("010"), 1 op (p_a=1, p_b=0) -> final (is_last='1')
        cfg_dst <= "11"; cfg_opcode <= "010"; cfg_p_a <= '1'; cfg_p_b <= '0';
        cfg_out_slot <= "00"; cfg_out_arg <= '0'; cfg_is_last <= '1';
        wait for CLK_PERIOD;

        cfg_wr <= '0';
        wait for CLK_PERIOD;

        -----------------------------------------------------------------------
        -- 3. op parse into slots 1 and 2 simultaniously
        -- slot 1 must start before slot 2
        -----------------------------------------------------------------------
        token_wr <= '1';

        -- slot 2 (op_a = 10, op_b = 20)
        token_dst <= "10"; token_arg <= '0'; token_data <= x"0A";
        wait for CLK_PERIOD;
        token_dst <= "10"; token_arg <= '1'; token_data <= x"14";
        wait for CLK_PERIOD;

        -- slot 2 ready (inst_valid = '1', selected_slot = "10")
        assert (inst_valid = '1' and selected_slot = "10" and selected_op_a = x"0A")
            report "FAIL Test 3a: Slot 2 should be active" severity error;

        -- slot 1 (op_a = 50, op_b = 15) - priority!
        token_dst <= "01"; token_arg <= '0'; token_data <= x"32";
        wait for CLK_PERIOD;
        token_dst <= "01"; token_arg <= '1'; token_data <= x"0F";
        wait for CLK_PERIOD;

        token_wr <= '0';

        -- slot 1 must be selected ("01") and give route ("10", arg '1')
        assert (inst_valid = '1' and selected_slot = "01" and selected_opcode = "001" and
                selected_op_a = x"32" and selected_dest_slot = "10" and selected_dest_arg = '1')
            report "FAIL Test 3b: Arbiter failed to prioritize Slot 1 over Slot 2" severity error;

        -----------------------------------------------------------------------
        -- 4. exec_ack
        -----------------------------------------------------------------------
        -- slot 1 -> rst, slot 2
        exec_ack <= '1';
        wait for CLK_PERIOD;
        exec_ack <= '0';

        assert (inst_valid = '1' and selected_slot = "10" and selected_opcode = "010" and
                selected_op_a = x"0A" and selected_dest_slot = "11")
            report "FAIL Test 4a: Slot 2 did not take bus after Slot 1 ack" severity error;

        -- slot 2, inst_valid goes '0'
        exec_ack <= '1';
        wait for CLK_PERIOD;
        exec_ack <= '0';

        assert (inst_valid = '0')
            report "FAIL Test 4b: inst_valid should drop to 0 when all slots are empty" severity error;

        -----------------------------------------------------------------------
        -- 5. slot 3 (is_last = '1')
        -----------------------------------------------------------------------
        token_wr <= '1';
        token_dst <= "11"; token_arg <= '0'; token_data <= x"63"; -- 99
        wait for CLK_PERIOD;
        token_wr <= '0';

        assert (inst_valid = '1' and selected_slot = "11" and selected_is_last = '1' and selected_op_a = x"63")
            report "FAIL Test 5: Slot 3 final flag or data mismatch" severity error;

        exec_ack <= '1';
        wait for CLK_PERIOD;
        exec_ack <= '0';

        assert (inst_valid = '0')
            report "FAIL Test 5b: Final slot did not clear" severity error;

        report "ALL INSTRUCTION_MEMORY TESTS PASSED!" severity note;
        wait;
    end process;
end Sim;
