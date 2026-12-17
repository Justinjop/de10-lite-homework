library ieee;
use ieee.std_logic_1164.all;

entity decoder_7seg is
	port(
			BCD:in integer range 0 to 9;
			HEX:out std_logic_vector(6 downto 0)
			);
end decoder_7seg;

architecture decoder_7seg of decoder_7seg is
begin
	with BCD select
		HEX <= "1000000" when 0,
			   "1111001" when 1,
			   "0100100" when 2,
			   "0110000" when 3,
			   "0011001" when 4,
			   "0010010" when 5,
			   "0000010" when 6,
			   "1111000" when 7,
			   "0000000" when 8,
			   "0010000" when 9;
end decoder_7seg;
