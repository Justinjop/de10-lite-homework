library ieee;
use ieee.std_logic_1164.all;
use ieee.std_logic_unsigned.all;
use ieee.std_logic_arith.all;

entity MIPS is
	generic(
			LOCK:integer := 500000
			);
	port(
			CLOCK_50:in std_logic;
			BUTTON:in std_logic_vector(2 downto 0);
			SW:in std_logic_vector(9 downto 0);
			LEDG:out std_logic_vector(9 downto 0);
			HEX0_D,HEX1_D,HEX2_D,HEX3_D:out std_logic_vector(6 downto 0);
			HEX0_DP,HEX1_DP,HEX2_DP,HEX3_DP:out std_logic
			);
end MIPS;

architecture MIPS of MIPS is
	component Registers is
		port(
				clk:in std_logic;
				en:in std_logic;
				Reset:in std_logic;
				RegWrite:in std_logic;
				Read_register1:in integer range 0 to 31;
				Read_register2:in integer range 0 to 31;
				Write_register:in integer range 0 to 31;
				Write_data:in std_logic_vector(31 downto 0);
				Read_data1:out std_logic_vector(31 downto 0);
				Read_data2:out std_logic_vector(31 downto 0)
				);
	end component;

	component ALU is
		port(
				A:in std_logic_vector(31 downto 0);
				B:in std_logic_vector(31 downto 0);
				Operation:in std_logic_vector(3 downto 0);
				ALUresult:out std_logic_vector(31 downto 0);
				Zero:out std_logic
				);
	end component;

	component Data_memory is
		port(
				clk:in std_logic;
				en:in std_logic;
				Address:in integer range 0 to 63;
				Write_data:in std_logic_vector(31 downto 0);
				MemWrite:in std_logic;
				MemRead:in std_logic;
				Read_data:out std_logic_vector(31 downto 0)
				);
	end component;

	component Instruction_memory is
		port(
				Read_address:in integer range 0 to 63;
				Instruction:out std_logic_vector(31 downto 0)
				);
	end component;

	component Sign_extend is
		port(
				Inst15_0:in std_logic_vector(15 downto 0);
				Extendout:out std_logic_vector(31 downto 0)
				);
	end component;

	component Control is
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
	end component;

	component ALUControl is
		port(
				ALUOp:in std_logic_vector(1 downto 0);
				Inst5_0:in std_logic_vector(5 downto 0);
				Operation:out std_logic_vector(3 downto 0)
				);
	end component;

	component Add_32bit is
		port(
				A:in std_logic_vector(31 downto 0);
				B:in std_logic_vector(31 downto 0);
				Result:out std_logic_vector(31 downto 0)
				);
	end component;

	component digits is
		port(
				BIN:in integer range 0 to 9999;
				num3:out integer range 0 to 9;
				num2:out integer range 0 to 9;
				num1:out integer range 0 to 9;
				num0:out integer range 0 to 9
				);
	end component;

	component decoder_7seg is
		port(
				BCD:in integer range 0 to 9;
				HEX:out std_logic_vector(6 downto 0)
				);
	end component;

	signal clk,Reset,en:std_logic;
	signal r1,r2,b1,b2,b3,step:std_logic := '0';
	signal lock_cnt:integer range 0 to 16777215 := 0;

	signal PC:std_logic_vector(31 downto 0);
	signal Instruction:std_logic_vector(31 downto 0);
	signal Extendout:std_logic_vector(31 downto 0);
	signal Read_data1,Read_data2:std_logic_vector(31 downto 0);
	signal ALUResult,ALU_B:std_logic_vector(31 downto 0);
	signal Operation:std_logic_vector(3 downto 0);
	signal Zero:std_logic;
	signal Read_mem_data:std_logic_vector(31 downto 0);
	signal OutToLED,SWImport,Jump,Halt,RegImport,RegOutport:std_logic;
	signal Branch,RegDst,MemRead,MemtoReg,MemWrite,ALUSrc,RegWrite:std_logic;
	signal ALUOp:std_logic_vector(1 downto 0);
	signal rs,rt,rd:integer range 0 to 31;
	signal Read_register1,Read_register2,Write_register:integer range 0 to 31;
	signal mem_addr:integer range 0 to 63;
	signal Write_data:std_logic_vector(31 downto 0);
	signal Add_32bit_A,Add_32bit_B,AddResult:std_logic_vector(31 downto 0);
	signal Output:std_logic_vector(31 downto 0);
	signal LEDout:std_logic_vector(9 downto 0);
	signal BIN:integer range 0 to 9999;
	signal n3,n2,n1,n0:integer range 0 to 9;
begin
	clk <= CLOCK_50;
	Reset <= BUTTON(0);

	process(clk)
	begin
		if rising_edge(clk) then
			r1 <= SW(9);	r2 <= r1;
			b1 <= not BUTTON(2);	b2 <= b1;	b3 <= b2;
			step <= '0';
			if lock_cnt > 0 then
				lock_cnt <= lock_cnt - 1;
			elsif b2 = '1' and b3 = '0' then
				step <= '1';
				lock_cnt <= LOCK;
			end if;
		end if;
	end process;

	en <= '1' when r2 = '1' else step;

	process(clk,Reset)
	begin
		if Reset = '0' then
			PC <= (others => '0');
		elsif rising_edge(clk) then
			if en = '1' then
				if Branch = '1' and Zero = '1' then
					PC <= AddResult;
				elsif Jump = '1' then
					PC <= PC(31 downto 28) & Instruction(25 downto 0) & "00";
				elsif Halt = '0' then
					PC <= PC + 4;
				end if;
			end if;
		end if;
	end process;

Inst_Memory_part:
	Instruction_memory port map(conv_integer(PC(7 downto 2)),Instruction);

	rs <= conv_integer(Instruction(25 downto 21));
	rt <= conv_integer(Instruction(20 downto 16));
	rd <= conv_integer(Instruction(15 downto 11));
	Read_register1 <= rt when RegOutport = '1' or OutToLED = '1' else rs;
	Read_register2 <= rt;
	Write_register <= rd when RegDst = '1' else rt;
	Write_data <= x"0000" & Instruction(15 downto 0) when RegImport = '1' else
				  x"0000000" & SW(3 downto 0) when SWImport = '1' else
				  ALUResult when MemtoReg = '0' else
				  Read_mem_data;

Register_part:
	Registers port map(clk,en,Reset,RegWrite,Read_register1,Read_register2,
					   Write_register,Write_data,Read_data1,Read_data2);

	ALU_B <= Read_data2 when ALUSrc = '0' else Extendout;

ALU_part:
	ALU port map(Read_data1,ALU_B,Operation,ALUResult,Zero);

	mem_addr <= conv_integer(ALUResult(7 downto 2));

Data_mem:
	Data_memory port map(clk,en,mem_addr,Read_data2,
						 MemWrite,MemRead,Read_mem_data);

Control_part:
	Control port map(Instruction(31 downto 26),OutToLED,SWImport,Jump,Halt,
					 RegImport,RegOutport,RegDst,Branch,MemRead,MemtoReg,
					 ALUOp,MemWrite,ALUSrc,RegWrite);

ALUControl_part:
	ALUControl port map(ALUOp,Instruction(5 downto 0),Operation);

Sign_extend_part:
	Sign_extend port map(Instruction(15 downto 0),Extendout);

	Add_32bit_A <= PC + 4;
	Add_32bit_B <= Extendout(29 downto 0) & "00";

Add_32bit_part:
	Add_32bit port map(Add_32bit_A,Add_32bit_B,AddResult);

	process(clk,Reset)
	begin
		if Reset = '0' then
			Output <= x"00000000";
			LEDout <= "0000000000";
		elsif rising_edge(clk) then
			if en = '1' and RegOutport = '1' then
				Output <= Read_data1;
			end if;
			if en = '1' and OutToLED = '1' then
				LEDout <= Read_data1(9 downto 0);
			end if;
		end if;
	end process;

	LEDG <= LEDout;

	BIN <= conv_integer(Output(13 downto 0)) when Output < 10000 else 9999;

U0:digits port map(BIN,n3,n2,n1,n0);
HEX3_part:decoder_7seg port map(n3,HEX3_D);
HEX2_part:decoder_7seg port map(n2,HEX2_D);
HEX1_part:decoder_7seg port map(n1,HEX1_D);
HEX0_part:decoder_7seg port map(n0,HEX0_D);
	HEX0_DP <= '1';
	HEX1_DP <= '1';
	HEX2_DP <= '1';
	HEX3_DP <= '1';
end MIPS;
