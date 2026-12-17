library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity MIPS_tb is
end MIPS_tb;

architecture sim of MIPS_tb is
	constant T:time := 20 ns;
	signal clk:std_logic := '0';
	signal done:boolean := false;
	signal BUTTON:std_logic_vector(2 downto 0) := "110";
	signal SW:std_logic_vector(9 downto 0) := "1000000000";
	signal LEDG:std_logic_vector(9 downto 0);
	signal H0,H1,H2,H3:std_logic_vector(6 downto 0);
	signal P0,P1,P2,P3:std_logic;
	signal cyc:integer := 0;
	function dig(s:std_logic_vector(6 downto 0)) return integer is
	begin
		case s is
			when "1000000" => return 0; when "1111001" => return 1; when "0100100" => return 2;
			when "0110000" => return 3; when "0011001" => return 4; when "0010010" => return 5;
			when "0000010" => return 6; when "1111000" => return 7; when "0000000" => return 8;
			when "0010000" => return 9; when others => return -100000;
		end case;
	end dig;
	impure function val return integer is
	begin
		return ((dig(H3)*10 + dig(H2))*10 + dig(H1))*10 + dig(H0);
	end val;
begin
	clk <= not clk after T/2 when not done;
	dut:entity work.MIPS generic map(LOCK => 4)
		port map(clk,BUTTON,SW,LEDG,H0,H1,H2,H3,P0,P1,P2,P3);

	process(clk)
	begin
		if rising_edge(clk) then
			if BUTTON(0) = '1' then cyc <= cyc + 1; end if;
		end if;
	end process;

	process(LEDG,H0,H1,H2,H3)
	begin
		if BUTTON(0) = '1' and now > 0 ns then
			report "EV " & integer'image(cyc) & " " & integer'image(to_integer(unsigned(LEDG))) & " " & integer'image(val) severity note;
		end if;
	end process;

	process
	begin
		wait until rising_edge(clk);
		wait until rising_edge(clk);
		wait for 2 ns;
		BUTTON(0) <= '1';
		wait for 2500*T;
		done <= true;
		wait;
	end process;
end sim;
