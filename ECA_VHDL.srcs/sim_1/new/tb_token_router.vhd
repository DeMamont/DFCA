----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 13.11.2026 15:44:44
-- Design Name: 
-- Module Name: tb_token_router - Sim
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

entity tb_token_router is
--  Port ( );
end tb_token_router;

architecture Sim of tb_token_router is
component token_router
    Port ( 
        ext_token_wr : in  STD_LOGIC;
        ext_token_dst : in  STD_LOGIC_VECTOR(1 downto 0);
        ext_token_arg : in  STD_LOGIC;
        ext_token_data : in  STD_LOGIC_VECTOR(7 downto 0);
            
        inst_valid : in  STD_LOGIC;
        dst_slot : in  STD_LOGIC_VECTOR(1 downto 0);
        dst_arg : in  STD_LOGIC;
        is_last : in  STD_LOGIC;
            
        alu_data : in  STD_LOGIC_VECTOR(7 downto 0);
            
        mem_token_wr : out STD_LOGIC;
        mem_token_dst : out STD_LOGIC_VECTOR(1 downto 0);
        mem_token_arg : out STD_LOGIC;
        mem_token_data : out STD_LOGIC_VECTOR(7 downto 0);
            
        exec_ack : out STD_LOGIC;
          
        out_valid : out STD_LOGIC;
        out_data : out STD_LOGIC_VECTOR(7 downto 0)
    );
end component;

    signal ext_token_wr : STD_LOGIC := '0';
    signal ext_token_dst : STD_LOGIC_VECTOR(1 downto 0) := "00";
    signal ext_token_arg : STD_LOGIC := '0';
    signal ext_token_data : STD_LOGIC_VECTOR(7 downto 0) := (others => '0');

    signal inst_valid : STD_LOGIC := '0';
    signal dst_slot : STD_LOGIC_VECTOR(1 downto 0) := "00";
    signal dst_arg : STD_LOGIC := '0';
    signal is_last : STD_LOGIC := '0';

    signal alu_data : STD_LOGIC_VECTOR(7 downto 0) := (others => '0');

    signal mem_token_wr : STD_LOGIC;
    signal mem_token_dst : STD_LOGIC_VECTOR(1 downto 0);
    signal mem_token_arg : STD_LOGIC;
    signal mem_token_data : STD_LOGIC_VECTOR(7 downto 0);

    signal exec_ack : STD_LOGIC;
    signal out_valid : STD_LOGIC;
    signal out_data : STD_LOGIC_VECTOR(7 downto 0);

begin

    uut: token_router
        port map (
            ext_token_wr => ext_token_wr,
            ext_token_dst => ext_token_dst,
            ext_token_arg => ext_token_arg,
            ext_token_data => ext_token_data,
            inst_valid => inst_valid,
            dst_slot => dst_slot,
            dst_arg => dst_arg,
            is_last => is_last,
            alu_data => alu_data,
            mem_token_wr => mem_token_wr,
            mem_token_dst => mem_token_dst,
            mem_token_arg => mem_token_arg,
            mem_token_data => mem_token_data,
            exec_ack => exec_ack,
            out_valid => out_valid,
            out_data => out_data
        );

    stim_proc: process
    begin
        wait for 20 ns;

        -- 1:(inst_valid = '0')
        -- Result: mem_token_* <= ext_token_*, exec_ack = '0', out_valid = '0'
        inst_valid <= '0';
        ext_token_wr <= '1';
        ext_token_dst <= "01";
        ext_token_arg <= '1';
        ext_token_data <= x"0A";
        wait for 20 ns;

        assert (mem_token_wr = '1' and mem_token_dst = "01" and mem_token_data = x"0A" and exec_ack = '0')
            report "FAIL Test 1: External token passthrough failed" severity error;

        -- 2:(inst_valid = '1', is_last = '0').
        -- (ext_token_wr = '1'),
        -- Result: mem_token_data = x"19" (25), dst = "10", arg = '0', exec_ack = '1'

        inst_valid <= '1';
        is_last <= '0';
        dst_slot <= "10";
        dst_arg <= '0';
        alu_data <= x"19";
        wait for 20 ns;

        assert (mem_token_wr = '1' and mem_token_dst = "10" and mem_token_data = x"19" and exec_ack = '1' and out_valid = '0')
            report "FAIL Test 2: Internal feedback routing failed" severity error;

        -- 3:(inst_valid = '1', is_last = '1').
        -- Result: mem_token_wr = '0', out_valid = '1', out_data = x"64" (100), exec_ack = '1'
        ext_token_wr <= '0';
        inst_valid <= '1';
        is_last <= '1';
        dst_slot <= "00";
        alu_data <= x"64";
        wait for 20 ns;

        assert (mem_token_wr = '0' and out_valid = '1' and out_data = x"64" and exec_ack = '1')
            report "FAIL Test 3: Final output routing failed" severity error;

        -- 4:All 0.
        inst_valid <= '0';
        is_last <= '0';
        alu_data <= x"00";
        wait for 20 ns;

        assert (mem_token_wr = '0' and out_valid = '0' and exec_ack = '0')
            report "FAIL Test 4: Idle state failed" severity error;

        report "ALL TESTS PASSED SUCCESSFULLY!" severity note;
        wait;
    end process;

end Sim;
