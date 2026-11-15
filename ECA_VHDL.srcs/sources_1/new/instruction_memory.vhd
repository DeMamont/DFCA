----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 30.10.2026 17:25:32
-- Design Name: 
-- Module Name: instruction_memory - Behavioral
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

entity instruction_memory is
  Port (
    clk : in STD_LOGIC;
    rst : in STD_LOGIC;
    
    cfg_wr : in STD_LOGIC;
    cfg_dst : STD_LOGIC_VECTOR(1 downto 0);
    cfg_opcode : in STD_LOGIC_VECTOR(2 downto 0);
    cfg_p_a : STD_LOGIC;
    cfg_p_b : STD_LOGIC;
    cfg_out_slot : in  STD_LOGIC_VECTOR(1 downto 0);
    cfg_out_arg : in  STD_LOGIC;
    cfg_is_last : in  STD_LOGIC;
    
    token_wr : in STD_LOGIC;
    token_dst : in STD_LOGIC_VECTOR(1 downto 0);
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
end instruction_memory;

architecture Structural of instruction_memory is
    component instruction_slot
        Port (
            clk : in  STD_LOGIC;
            rst : in  STD_LOGIC;
            
            cfg_wr : in  STD_LOGIC;
            cfg_dst : in  STD_LOGIC_VECTOR(1 downto 0);
            cfg_opcode : in  STD_LOGIC_VECTOR(2 downto 0);
            cfg_p_a : in  STD_LOGIC;
            cfg_p_b : in  STD_LOGIC;
            cfg_out_slot : in STD_LOGIC_VECTOR(1 downto 0);
            cfg_out_arg : in STD_LOGIC;
            cfg_is_last : in STD_LOGIC;
            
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
     
     component priority_encoder
        Port (
            req : in STD_LOGIC_VECTOR(3 downto 0);
            valid : out STD_LOGIC;
            grant_idx : out STD_LOGIC_VECTOR(1 downto 0)
        );
     end component;
     
     signal req_bus : STD_LOGIC_VECTOR(3 downto 0);
     signal ack_bus : STD_LOGIC_VECTOR(3 downto 0);
     
     type opcode_array is array (0 to 3) of STD_LOGIC_VECTOR(2 downto 0);
     type data_array is array (0 to 3) of STD_LOGIC_VECTOR(7 downto 0);
     
     signal slot_opcodes : opcode_array;
     signal slot_op_a : data_array;
     signal slot_op_b : data_array;
     signal pr_grant : STD_LOGIC_VECTOR(1 downto 0);
     signal pr_valid : STD_LOGIC;
     
     type slot_id_array is array (0 to 3) of STD_LOGIC_VECTOR(1 downto 0);
     type flag_array  is array (0 to 3) of STD_LOGIC;
         
     signal slot_dest_slot : slot_id_array;
     signal slot_dest_arg : flag_array;
     signal slot_is_last : flag_array;

begin
    gen_slots: for i in 0 to 3 generate
        constant SLOT_ID : STD_LOGIC_VECTOR(1 downto 0) := 
            STD_LOGIC_VECTOR(to_unsigned(i, 2));
    begin
        slot_inst: instruction_slot
            port map (
                clk => clk,
                rst => rst,
                cfg_wr => cfg_wr,
                cfg_dst => cfg_dst,
                cfg_opcode => cfg_opcode,
                cfg_p_a => cfg_p_a,
                cfg_p_b => cfg_p_b,
                token_wr => token_wr,
                token_dst => token_dst,
                token_arg => token_arg,
                token_data => token_data,
                MY_ID => SLOT_ID,
                fire_ack => ack_bus(i),
                ready => req_bus(i),
                opcode_out => slot_opcodes(i),
                op_a_out => slot_op_a(i),
                op_b_out => slot_op_b(i),
                cfg_out_slot => cfg_out_slot,
                cfg_out_arg => cfg_out_arg,
                cfg_is_last => cfg_is_last,
                dest_slot_out => slot_dest_slot(i),
                dest_arg_out => slot_dest_arg(i),
                is_last_out => slot_is_last(i)
            );
    end generate;

    arbiter_inst: priority_encoder
        port map (
            req       => req_bus,
            valid     => pr_valid,
            grant_idx => pr_grant
        );

    process(pr_grant, exec_ack, pr_valid)
    begin
        ack_bus <= "0000";
        if pr_valid = '1' and exec_ack = '1' then
            case pr_grant is
                when "00" => ack_bus(0) <= '1';
                when "01" => ack_bus(1) <= '1';
                when "10" => ack_bus(2) <= '1';
                when "11" => ack_bus(3) <= '1';
                when others => ack_bus <= "0000";
            end case;
        end if;
    end process;

    process(pr_grant, slot_opcodes, slot_op_a, slot_op_b, slot_dest_slot, slot_dest_arg, slot_is_last)
        begin
        case pr_grant is
            when "00" =>
                selected_opcode <= slot_opcodes(0);
                selected_op_a <= slot_op_a(0);
                selected_op_b <= slot_op_b(0);
                selected_dest_slot <= slot_dest_slot(0);
                selected_dest_arg <= slot_dest_arg(0);
                selected_is_last <= slot_is_last(0);
            when "01" =>
                selected_opcode <= slot_opcodes(1);
                selected_op_a <= slot_op_a(1);
                selected_op_b <= slot_op_b(1);
                selected_dest_slot <= slot_dest_slot(1);
                selected_dest_arg <= slot_dest_arg(1);
                selected_is_last <= slot_is_last(1);
            when "10" =>
                selected_opcode <= slot_opcodes(2);
                selected_op_a <= slot_op_a(2);
                selected_op_b <= slot_op_b(2);
                selected_dest_slot <= slot_dest_slot(2);
                selected_dest_arg <= slot_dest_arg(2);
                selected_is_last <= slot_is_last(2);
            when "11" =>
                selected_opcode <= slot_opcodes(3);
                selected_op_a <= slot_op_a(3);
                selected_op_b <= slot_op_b(3);
                selected_dest_slot <= slot_dest_slot(3);
                selected_dest_arg <= slot_dest_arg(3);
                selected_is_last <= slot_is_last(3);
            when others =>
                selected_opcode <= "000";
                selected_op_a <= (others => '0');
                selected_op_b <= (others => '0');
                selected_dest_slot <= "00";
                selected_dest_arg <= '0';
                selected_is_last <= '0';
        end case;
    end process;

    inst_valid    <= pr_valid;
    selected_slot <= pr_grant;

end Structural;
