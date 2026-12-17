library ieee;
use ieee.std_logic_1164.all;

entity Instruction_memory is
	port(
			Read_address:in integer range 0 to 63;
			Instruction:out std_logic_vector(31 downto 0)
			);
end Instruction_memory;

architecture Instruction_memory of Instruction_memory is
	type mem_array is array (0 to 63) of std_logic_vector(31 downto 0);
	constant memory:mem_array := (
				x"fc010001",x"fc040004",x"fc0a000a",x"fc020000",
				x"ac020000",x"fc020001",x"ac020004",x"fc020003",
				x"ac020008",x"fc020008",x"ac02000c",x"fc020001",
				x"ac020010",x"fc020000",x"ac020014",x"fc020004",
				x"ac020018",x"fc020006",x"ac02001c",x"fc030028",
				x"fc050050",x"ac600000",x"00641820",x"10650001",
				x"08000015",x"fc030000",x"fc050020",x"8c620000",
				x"00421020",x"00421020",x"8c460028",x"00c13020",
				x"ac460028",x"00641820",x"10650001",x"0800001b",
				x"f0020000",x"004a382a",x"10e0fffd",x"00423820",
				x"00e74020",x"8d060028",x"01084820",x"01294820",
				x"01294820",x"01295820",x"012b4820",x"01284820",
				x"01264820",x"f8090000",x"08000024",
				others => x"00000000");
begin
	Instruction <= memory(Read_address);
end Instruction_memory;
