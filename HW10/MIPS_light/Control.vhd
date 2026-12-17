library ieee;
use ieee.std_logic_1164.all;

entity Control is
	port(
			Inst31_26:in std_logic_vector(5 downto 0);
			OutToLED:out std_logic;
			SWImport:out std_logic;
			Jump:out std_logic;
			Halt:out std_logic;
			RegImport:out std_logic;
			RegOutport:out std_logic;
			RegDst:out std_logic;
			Branch:out std_logic;
			MemRead:out std_logic;
			MemtoReg:out std_logic;
			ALUOp:out std_logic_vector(1 downto 0);
			MemWrite:out std_logic;
			ALUSrc:out std_logic;
			RegWrite:out std_logic
			);
end Control;

architecture Control of Control is
	signal tmp:std_logic_vector(14 downto 0);
begin
	with Inst31_26 select
		tmp <= "000000100100010" when "000000",
			   "000000011110000" when "100011",
			   "000000010001000" when "101011",
			   "000000000000101" when "000100",
			   "000010000100011" when "111111",
			   "000001000000011" when "111110",
			   "000100000000011" when "111101",
			   "001000000000011" when "000010",
			   "010000000100011" when "111100",
			   "100000000000011" when "111011",
			   "000000000000000" when others;

	OutToLED <= tmp(14);
	SWImport <= tmp(13);
	Jump <= tmp(12);
	Halt <= tmp(11);
	RegImport <= tmp(10);
	RegOutport <= tmp(9);
	RegDst <= tmp(8);
	ALUSrc <= tmp(7);
	MemtoReg <= tmp(6);
	RegWrite <= tmp(5);
	MemRead <= tmp(4);
	MemWrite <= tmp(3);
	Branch <= tmp(2);
	ALUOp <= tmp(1 downto 0);
end Control;
