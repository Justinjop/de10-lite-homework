library ieee;
use ieee.std_logic_1164.all;

entity Sign_extend is
	port(
			Inst15_0:in std_logic_vector(15 downto 0);
			Extendout:out std_logic_vector(31 downto 0)
			);
end Sign_extend;

architecture Sign_extend of Sign_extend is
begin
	Extendout <= x"0000" & Inst15_0 when Inst15_0(15) = '0' else
				 x"FFFF" & Inst15_0;
end Sign_extend;
