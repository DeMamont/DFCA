----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 14.11.2026 00:19:06
-- Design Name: 
-- Module Name: tb_top_level - Sim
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

entity tb_top_level is
--  Port ( );
end tb_top_level;

architecture Sim of tb_top_level is
component top_level
        Port (
            clk            : in  STD_LOGIC;
            rst            : in  STD_LOGIC;

            cfg_wr         : in  STD_LOGIC;
            cfg_dst        : in  STD_LOGIC_VECTOR(1 downto 0);
            cfg_opcode     : in  STD_LOGIC_VECTOR(2 downto 0);
            cfg_p_a        : in  STD_LOGIC;
            cfg_p_b        : in  STD_LOGIC;
            cfg_out_slot   : in  STD_LOGIC_VECTOR(1 downto 0);
            cfg_out_arg    : in  STD_LOGIC;
            cfg_is_last    : in  STD_LOGIC;

            ext_token_wr   : in  STD_LOGIC;
            ext_token_dst  : in  STD_LOGIC_VECTOR(1 downto 0);
            ext_token_arg  : in  STD_LOGIC;
            ext_token_data : in  STD_LOGIC_VECTOR(7 downto 0);

            out_valid      : out STD_LOGIC;
            out_data       : out STD_LOGIC_VECTOR(7 downto 0)
        );
    end component;

    -- 100 MHz
    constant CLK_PERIOD : time := 10 ns;

    -- Opcodes
    constant OP_ADD : STD_LOGIC_VECTOR(2 downto 0) := "001";
    constant OP_SUB : STD_LOGIC_VECTOR(2 downto 0) := "010";
    constant OP_MUL : STD_LOGIC_VECTOR(2 downto 0) := "011";

    -- Connection signals
    signal clk            : STD_LOGIC := '0';
    signal rst            : STD_LOGIC := '0';

    signal cfg_wr         : STD_LOGIC := '0';
    signal cfg_dst        : STD_LOGIC_VECTOR(1 downto 0) := "00";
    signal cfg_opcode     : STD_LOGIC_VECTOR(2 downto 0) := "000";
    signal cfg_p_a        : STD_LOGIC := '0';
    signal cfg_p_b        : STD_LOGIC := '0';
    signal cfg_out_slot   : STD_LOGIC_VECTOR(1 downto 0) := "00";
    signal cfg_out_arg    : STD_LOGIC := '0';
    signal cfg_is_last    : STD_LOGIC := '0';

    signal ext_token_wr   : STD_LOGIC := '0';
    signal ext_token_dst  : STD_LOGIC_VECTOR(1 downto 0) := "00";
    signal ext_token_arg  : STD_LOGIC := '0';
    signal ext_token_data : STD_LOGIC_VECTOR(7 downto 0) := (others => '0');

    signal out_valid      : STD_LOGIC;
    signal out_data       : STD_LOGIC_VECTOR(7 downto 0);

begin

    uut: top_level
        port map (
            clk            => clk,
            rst            => rst,
            cfg_wr         => cfg_wr,
            cfg_dst        => cfg_dst,
            cfg_opcode     => cfg_opcode,
            cfg_p_a        => cfg_p_a,
            cfg_p_b        => cfg_p_b,
            cfg_out_slot   => cfg_out_slot,
            cfg_out_arg    => cfg_out_arg,
            cfg_is_last    => cfg_is_last,
            ext_token_wr   => ext_token_wr,
            ext_token_dst  => ext_token_dst,
            ext_token_arg  => ext_token_arg,
            ext_token_data => ext_token_data,
            out_valid      => out_valid,
            out_data       => out_data
        );

    -- CLK PERIOD generator
    clk_process: process
    begin
        clk <= '0';
        wait for CLK_PERIOD / 2;
        clk <= '1';
        wait for CLK_PERIOD / 2;
    end process;

    -- Main route test
    stim_proc: process
    begin
        -----------------------------------------------------------------------
        -- 1. CPU reset
        -----------------------------------------------------------------------
        rst <= '1';
        wait for CLK_PERIOD * 2;
        rst <= '0';
        wait for CLK_PERIOD;

        -----------------------------------------------------------------------
        -- 2. ((A + B) * (C - D)) * E
        -----------------------------------------------------------------------
        cfg_wr <= '1';

        -- Slot 0: A + B -> result in slot 2, arg A ('0')
        cfg_dst      <= "00";
        cfg_opcode   <= OP_ADD;
        cfg_p_a      <= '1';
        cfg_p_b      <= '1';
        cfg_out_slot <= "10";
        cfg_out_arg  <= '0';
        cfg_is_last  <= '0';
        wait for CLK_PERIOD;

        -- Слот 1: C - D -> result in slot 2, arg B ('1')
        cfg_dst      <= "01";
        cfg_opcode   <= OP_SUB;
        cfg_p_a      <= '1';
        cfg_p_b      <= '1';
        cfg_out_slot <= "10";
        cfg_out_arg  <= '1';
        cfg_is_last  <= '0';
        wait for CLK_PERIOD;

        -- Слот 2: (slot 0) * (slot 1) -> result in slot 3, arg A ('0')
        cfg_dst      <= "10";
        cfg_opcode   <= OP_MUL;
        cfg_p_a      <= '1';
        cfg_p_b      <= '1';
        cfg_out_slot <= "11";
        cfg_out_arg  <= '0';
        cfg_is_last  <= '0';
        wait for CLK_PERIOD;

        -- Слот 3: (slot 2) * E -> final result (is_last = '1')
        cfg_dst      <= "11";
        cfg_opcode   <= OP_MUL;
        cfg_p_a      <= '1';
        cfg_p_b      <= '1';
        cfg_out_slot <= "00";
        cfg_out_arg  <= '0';
        cfg_is_last  <= '1';
        wait for CLK_PERIOD;

        cfg_wr <= '0';
        wait for CLK_PERIOD;

        -----------------------------------------------------------------------
        -- 3. SUPPLYING INPUT TOKENS (A, B, C, D, E)
        -- Important: as soon as A and B arrive in Slot 0, the processor will
        -- automatically begin computing Slot 0! During this clock cycle, the router
        -- will lock the external bus; therefore, any subsequent external token
        -- must be supplied during a pause-or, alternatively, you should first
        -- load the initial operands into all slots, and only then provide the
        -- "triggers" (the second operands).
        -----------------------------------------------------------------------
        ext_token_wr <= '1';

        -- First args (no one is ready yet):
        -- A = 3 -> slot 0, arg A ('0')
        ext_token_dst  <= "00";
        ext_token_arg  <= '0';
        ext_token_data <= std_logic_vector(to_unsigned(3, 8));
        wait for CLK_PERIOD;

        -- C = 10 -> slot 1, arg A ('0')
        ext_token_dst  <= "01";
        ext_token_arg  <= '0';
        ext_token_data <= std_logic_vector(to_unsigned(10, 8));
        wait for CLK_PERIOD;

        -- E = 3 -> slot 3, arg B ('1')
        ext_token_dst  <= "11";
        ext_token_arg  <= '1';
        ext_token_data <= std_logic_vector(to_unsigned(3, 8));
        wait for CLK_PERIOD;

        -- Now B = 2 -> slot 0, arg B ('1').
        -- slot 0 becomes ready! in the next period it will .
        ext_token_dst  <= "00";
        ext_token_arg  <= '1';
        ext_token_data <= std_logic_vector(to_unsigned(2, 8));
        wait for CLK_PERIOD;

        -- Pause on 1 period, while slot 0 moves (3+2=5) into slot 2
        ext_token_wr <= '0';
        wait for CLK_PERIOD;

        -- D = 6 -> slot 1, arg B ('1').
        -- this will start: slot 1 (10-6=4) -> slot 2 (5*4=20) -> slot 3 (20*3=60)!
        ext_token_wr   <= '1';
        ext_token_dst  <= "01";
        ext_token_arg  <= '1';
        ext_token_data <= std_logic_vector(to_unsigned(6, 8));
        wait for CLK_PERIOD;

        ext_token_wr <= '0';

        -----------------------------------------------------------------------
        -- 4. FINAL RESULT (out_valid = '1')
        -----------------------------------------------------------------------
        wait until out_valid = '1';
        
        -- checking output is 60 (0x3C)
        assert (to_integer(unsigned(out_data)) = 60)
            report "ERROR: Expected 60, got " & integer'image(to_integer(unsigned(out_data)))
            severity error;

        report "VICTORY! Dataflow processor computed ((3+2)*(10-6))*3 = " & 
               integer'image(to_integer(unsigned(out_data))) severity note;

        wait for CLK_PERIOD * 5;
        wait;
    end process;
end Sim;
