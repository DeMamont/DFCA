----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 13.11.2026 15:58:38
-- Design Name: 
-- Module Name: top_level - Structural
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

entity top_level is
    Port (
        clk : in STD_LOGIC;
        rst : in STD_LOGIC;

        cfg_wr : in STD_LOGIC;
        cfg_dst : in STD_LOGIC_VECTOR(1 downto 0);
        cfg_opcode : in STD_LOGIC_VECTOR(2 downto 0);
        cfg_p_a : in STD_LOGIC;
        cfg_p_b : in STD_LOGIC;
        cfg_out_slot : in STD_LOGIC_VECTOR(1 downto 0);
        cfg_out_arg : in STD_LOGIC;
        cfg_is_last : in STD_LOGIC;

        ext_token_wr : in STD_LOGIC;
        ext_token_dst : in STD_LOGIC_VECTOR(1 downto 0);
        ext_token_arg : in STD_LOGIC;
        ext_token_data : in STD_LOGIC_VECTOR(7 downto 0);

        out_valid : out STD_LOGIC;
        out_data : out STD_LOGIC_VECTOR(7 downto 0)
    );
end top_level;

architecture Structural of top_level is
    component instruction_memory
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
    end component;

    component alu
        Port (
            opcode : in STD_LOGIC_VECTOR(2 downto 0);
            op_a : in STD_LOGIC_VECTOR(7 downto 0);
            op_b : in STD_LOGIC_VECTOR(7 downto 0);
          
            alu_out : out STD_LOGIC_VECTOR(7 downto 0)
        );
    end component;

    component token_router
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
    end component;

    signal s_opcode : STD_LOGIC_VECTOR(2 downto 0);
    signal s_op_a : STD_LOGIC_VECTOR(7 downto 0);
    signal s_op_b : STD_LOGIC_VECTOR(7 downto 0);
    signal s_alu_result : STD_LOGIC_VECTOR(7 downto 0);
    
    signal s_token_wr : STD_LOGIC;
    signal s_token_dst : STD_LOGIC_VECTOR(1 downto 0);
    signal s_token_arg : STD_LOGIC;
    signal s_token_data : STD_LOGIC_VECTOR(7 downto 0);
    
    signal s_exec_ack : STD_LOGIC;
    signal s_inst_valid : STD_LOGIC;
    signal s_is_last : STD_LOGIC;
    
    signal s_slot_out : STD_LOGIC_VECTOR(1 downto 0);
    signal s_arg_out : STD_LOGIC;
    
begin

    inst_alu : alu
        port map (
            opcode => s_opcode,
            op_a => s_op_a,
            op_b => s_op_b,
            alu_out => s_alu_result
        );
        
    inst_token_touter : token_router
        port map (
            ext_token_wr => ext_token_wr,
            ext_token_dst => ext_token_dst,
            ext_token_arg => ext_token_arg,
            ext_token_data => ext_token_data,
            
            inst_valid => s_inst_valid,
            dst_slot => s_slot_out,
            dst_arg => s_arg_out,
            is_last => s_is_last,
              
            alu_data => s_alu_result,
                       
            mem_token_wr => s_token_wr,
            mem_token_dst => s_token_dst,
            mem_token_arg => s_token_arg,
            mem_token_data => s_token_data,
                       
            exec_ack => s_exec_ack,
                        
            out_valid => out_valid,
            out_data => out_data
        );
        
    inst_instruction_memory : instruction_memory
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
            
            token_wr => s_token_wr,
            token_dst => s_token_dst,
            token_arg => s_token_arg,
            token_data => s_token_data,      
            
            exec_ack => s_exec_ack,
        
            inst_valid => s_inst_valid,
            selected_slot => open,
            selected_opcode => s_opcode,
            selected_op_a => s_op_a,
            selected_op_b => s_op_b,
            selected_dest_slot => s_slot_out,
            selected_dest_arg => s_arg_out,
            selected_is_last => s_is_last
        );        
end Structural;
