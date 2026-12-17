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
	signal SW:std_logic_vector(9 downto 0) := (others => '0');
	signal LEDG:std_logic_vector(9 downto 0);
	signal H0,H1,H2,H3:std_logic_vector(6 downto 0);
	signal P0,P1,P2,P3:std_logic;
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
	type cnt_t is array (0 to 9) of integer;
	constant CNT:cnt_t := (2,2,0,1,1,0,1,0,1,0);
begin
	clk <= not clk after T/2 when not done;
	dut:entity work.MIPS generic map(LOCK => 4)
		port map(clk,BUTTON,SW,LEDG,H0,H1,H2,H3,P0,P1,P2,P3);
	process
	begin
		wait for 5*T;
		BUTTON(0) <= '1';
		wait for 5*T;
		assert LEDG = "0000000000" and val = 0 report "reset" severity failure;
		for k in 1 to 3 loop
			BUTTON(2) <= '0'; wait for 4*T; BUTTON(2) <= '1'; wait for 8*T;
			assert to_integer(unsigned(LEDG)) = k report "step " & integer'image(k) severity failure;
		end loop;
		SW(9) <= '1';
		wait for 1000*T;
		for d in 0 to 9 loop
			SW(3 downto 0) <= std_logic_vector(to_unsigned(d,4));
			wait for 40*T;
			assert val = 100*d + CNT(d) report "digit " & integer'image(d) & " shows " & integer'image(val) severity failure;
			report "digit " & integer'image(d) & " -> " & integer'image(val) severity note;
		end loop;
		SW(3 downto 0) <= "1100";
		wait for 40*T;
		assert val = 900 report "SW > 9 must keep the last value" severity failure;
		report "HW9 testbench: ALL PASSED" severity note;
		done <= true;
		wait;
	end process;
end sim;
