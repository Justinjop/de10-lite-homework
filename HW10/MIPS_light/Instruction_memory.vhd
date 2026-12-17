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
				x"fc010001",x"fc0a0007",x"fc0b0078",x"fc0c0380",
				x"ec0a0000",x"fc0f0005",x"f80f0000",x"fc050002",
				x"fc0d0001",x"08000024",x"01e17822",x"11e00001",
				x"08000006",x"fc0e0003",x"f80e0000",x"ec0b0000",
				x"fc050001",x"fc0d0002",x"08000024",x"ec000000",
				x"fc050001",x"fc0d0003",x"08000024",x"01c17022",
				x"11c00001",x"0800000e",x"ec0c0000",x"fc0f0005",
				x"f80f0000",x"fc050002",x"fc0d0004",x"08000024",
				x"01e17822",x"11e00001",x"0800001c",x"08000004",
				x"fc0600c8",x"fc07a2c1",x"00e13822",x"10e00001",
				x"08000026",x"00c13022",x"10c00001",x"08000025",
				x"00a12822",x"10a00001",x"08000024",x"01a16822",
				x"11a0ffd9",x"01a16822",x"11a0ffe0",x"01a16822",
				x"11a0ffe2",x"08000020",
				others => x"00000000");
begin
	Instruction <= memory(Read_address);
end Instruction_memory;
