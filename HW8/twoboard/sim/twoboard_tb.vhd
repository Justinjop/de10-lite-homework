library ieee;
use ieee.std_logic_1164.all;

entity twoboard_tb is
end twoboard_tb;

architecture sim of twoboard_tb is
	constant T:time := 20 ns;
	constant STEP:integer := 40;
	signal clk:std_logic := '0';
	signal done:boolean := false;
	signal SWA:std_logic_vector(9 downto 0) := "0000000000";
	signal SWB:std_logic_vector(9 downto 0) := "1000000000";
	signal BA,BB:std_logic_vector(2 downto 0) := "111";
	signal AB,BAw,RAB,RBA:std_logic;
	signal LA,LB:std_logic_vector(9 downto 0);

	function led(i:integer) return std_logic_vector is
		variable v:std_logic_vector(9 downto 0) := (others => '0');
	begin
		v(i) := '1';
		return v;
	end led;
	constant OFF:std_logic_vector(9 downto 0) := (others => '0');
begin
	clk <= not clk after T/2 when not done;

	A:entity work.twoboard generic map(STEP,8,24)
		port map(CLOCK_50=>clk, SW=>SWA, BUTTON=>BA, RX=>BAw, RST_IN=>RBA, TX=>AB, RST_OUT=>RAB, LEDG=>LA);
	B:entity work.twoboard generic map(STEP,8,24)
		port map(CLOCK_50=>clk, SW=>SWB, BUTTON=>BB, RX=>AB, RST_IN=>RAB, TX=>BAw, RST_OUT=>RBA, LEDG=>LB);

	process
		procedure hitA is begin BA(2) <= '0'; wait for 5*T; BA(2) <= '1'; end hitA;
		procedure hitB is begin BB(0) <= '0'; wait for 5*T; BB(0) <= '1'; end hitB;
		procedure start is
		begin
			SWA(0) <= '0'; SWB(0) <= '0'; wait for 10*T;
			SWA(0) <= '1'; SWB(0) <= '1'; wait for 10*T;
			assert LA=led(9) and LB=OFF report "reset: A must serve" severity failure;
		end start;
	begin
		start;
		hitB; wait for 3*STEP*T;
		assert LA=led(9) and LB=OFF report "B served first" severity failure;

		hitA;
		for i in 8 downto 0 loop
			wait until LA=led(i) for 2*STEP*T;
			assert LA=led(i) and LB=OFF report "A to net" severity failure;
		end loop;
		for i in 9 downto 0 loop
			wait until LB=led(i) for 2*STEP*T;
			assert LB=led(i) and LA=OFF report "net to B" severity failure;
		end loop;
		hitB;
		for i in 1 to 9 loop
			wait until LB=led(i) for 2*STEP*T;
			assert LB=led(i) report "B return" severity failure;
		end loop;
		for i in 0 to 9 loop
			wait until LA=led(i) for 2*STEP*T;
			assert LA=led(i) and LB=OFF report "back to A" severity failure;
		end loop;
		hitA;
		wait until LB=led(0) for 30*STEP*T;
		assert LB=led(0) report "A return" severity failure;

		wait until LB=OFF for 20*STEP*T;
		wait for 40*T;
		assert LB=OFF and LA=led(9) report "B misses, A serves" severity failure;

		hitA;
		wait until LB=led(1) for 30*STEP*T;
		hitB;
		wait for 2*STEP*T;
		assert LB=OFF and LA=led(9) report "B early press, A serves" severity failure;

		hitA;
		wait until LB=led(0) for 30*STEP*T;
		hitB;
		wait for 30*STEP*T;
		assert LA=OFF and LB=led(0) report "A misses, B serves" severity failure;
		hitB;
		wait until LA=led(9) for 30*STEP*T;
		assert LA=led(9) report "B serve reaches A" severity failure;

		SWB(0) <= '0'; wait for 10*T;
		assert LA=led(9) and LB=OFF report "reset from B" severity failure;
		SWB(0) <= '1'; wait for 3*STEP*T;
		assert LA=led(9) and LB=OFF report "after reset from B" severity failure;

		report "twoboard testbench: ALL PASSED" severity note;
		done <= true;
		wait;
	end process;
end sim;
