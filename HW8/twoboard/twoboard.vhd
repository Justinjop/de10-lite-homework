library ieee;
use ieee.std_logic_1164.all;

entity twoboard is
	generic(
			STEP_CLKS:integer := 10000000;
			BALL_CLKS:integer := 50000;
			MISS_CLKS:integer := 150000
			);
	port(
			CLOCK_50:in std_logic;
			SW:in std_logic_vector(9 downto 0);
			BUTTON:in std_logic_vector(2 downto 0);
			RX:in std_logic;
			RST_IN:in std_logic;
			TX:out std_logic;
			RST_OUT:out std_logic;
			LEDG:out std_logic_vector(9 downto 0);
			HEX0_D,HEX1_D,HEX2_D,HEX3_D:out std_logic_vector(6 downto 0);
			HEX0_DP,HEX1_DP,HEX2_DP,HEX3_DP:out std_logic
			);
end twoboard;

architecture twoboard of twoboard is
	type state_type is (S_SERVE,S_OUT,S_AWAY,S_IN);
	signal st:state_type := S_AWAY;
	signal pos:integer range 0 to 9 := 9;
	signal clk,right_side,btn:std_logic;
	signal s1,s2,r1,r2:std_logic := '0';
	signal k1,k2,k3,press:std_logic := '0';
	signal x1,x2:std_logic := '1';
	signal q1,q2:std_logic := '1';
	signal reset:std_logic;
	signal cnt:integer range 0 to 16777215 := 0;
	signal low:integer range 0 to 262143 := 0;
	signal send:integer range 0 to 262143 := 0;
	signal got_ball,got_miss:std_logic := '0';
begin
	clk <= CLOCK_50;
	right_side <= s2;
	btn <= BUTTON(0) when right_side='1' else BUTTON(2);
	reset <= '1' when r2='0' or q2='0' else '0';

	process(clk)
	begin
		if rising_edge(clk) then
			r1 <= SW(0);	r2 <= r1;
			s1 <= SW(9);	s2 <= s1;
			k1 <= not btn;	k2 <= k1;	k3 <= k2;
			x1 <= RX;		x2 <= x1;
			q1 <= RST_IN;	q2 <= q1;
		end if;
	end process;

	process(clk)
	begin
		if rising_edge(clk) then
			got_ball <= '0';
			got_miss <= '0';
			if x2='0' then
				if low < 262143 then low <= low+1; end if;
			else
				if low >= (BALL_CLKS+MISS_CLKS)/2 then
					got_miss <= '1';
				elsif low >= BALL_CLKS/2 then
					got_ball <= '1';
				end if;
				low <= 0;
			end if;
		end if;
	end process;

	process(clk)
		variable tick:boolean;
	begin
		if rising_edge(clk) then
			tick := cnt >= STEP_CLKS-1;
			if tick then
				cnt <= 0;
				press <= '0';
			else
				cnt <= cnt+1;
			end if;
			if k2='1' and k3='0' then press <= '1'; end if;
			if send > 0 then send <= send-1; end if;

			if reset='1' then
				if right_side='1' then
					st <= S_AWAY;
				else
					st <= S_SERVE;
				end if;
				pos <= 9;
				press <= '0';
				send <= 0;
			else
				case st is
					when S_SERVE =>
						pos <= 9;
						if press='1' then
							st <= S_OUT;
							press <= '0';
							cnt <= 0;
						end if;
					when S_OUT =>
						if tick then
							if pos > 0 then
								pos <= pos-1;
							else
								st <= S_AWAY;
								send <= BALL_CLKS;
							end if;
						end if;
					when S_AWAY =>
						if got_ball='1' then
							st <= S_IN;
							pos <= 0;
							cnt <= 0;
							press <= '0';
						elsif got_miss='1' then
							st <= S_SERVE;
							press <= '0';
						end if;
					when S_IN =>
						if tick then
							if pos < 8 then
								pos <= pos+1;
							elsif pos=8 and press='0' then
								pos <= 9;
							elsif pos=9 and press='1' then
								st <= S_OUT;
								pos <= 8;
							else
								st <= S_AWAY;
								send <= MISS_CLKS;
							end if;
						end if;
				end case;
			end if;
		end if;
	end process;

	process(st,pos,right_side)
	begin
		LEDG <= "0000000000";
		if st /= S_AWAY then
			for i in 0 to 9 loop
				if (right_side='0' and i=pos) or (right_side='1' and i=9-pos) then
					LEDG(i) <= '1';
				end if;
			end loop;
		end if;
	end process;

	TX <= '0' when send > 0 else '1';
	RST_OUT <= r2;

	HEX0_D <= "1111111";
	HEX1_D <= "1111111";
	HEX2_D <= "1111111";
	HEX3_D <= "1111111";
	HEX0_DP <= '1';
	HEX1_DP <= '1';
	HEX2_DP <= '1';
	HEX3_DP <= '1';
end twoboard;
