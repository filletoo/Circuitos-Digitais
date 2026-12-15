LIBRARY ieee;
USE ieee.std_logic_1164.all;

ENTITY operacoes_vhdl IS
  PORT (
   	-- Entradas do primeiro decimal
   	a0, a1, a2, a3, a4, a5, a6, a7, a8, a9: IN std_logic;
   	-- Entradas do segundo decimal
   	b0, b1, b2, b3, b4, b5, b6, b7, b8, b9: IN std_logic;
   	-- Chaves seletoras
   	SA, SB: IN std_logic;

	-- Saídas para os display das entradas
	E_a0, E_b0, E_c0, E_d0, E_e0, E_f0, E_g0: OUT std_logic;
	E_a1, E_b1, E_c1, E_d1, E_e1, E_f1, E_g1: OUT std_logic;
   	
	-- Saídas para o Display da Unidade
	S_a0, S_b0, S_c0, S_d0, S_e0, S_f0, S_g0: OUT std_logic;
	-- Saídas para o Display da Dezena
	S_a1, S_b1, S_c1, S_d1, S_e1, S_f1, S_g1: OUT std_logic
  );
END operacoes_vhdl;

ARCHITECTURE Comportamento OF operacoes_vhdl IS
	-- Displays das entradas
	signal A_display, B_display: std_logic_vector(3 downto 0);

	-- Decimais convertidos para binários de 4 bits	
   	signal A_bin, B_bin : std_logic_vector(3 downto 0);

	-- Seletores
	signal S00, S01, S10, S11: std_logic;
	
   	-- Signal para a soma
   	signal A_bin_soma, B_bin_soma : std_logic_vector(3 downto 0);
   	signal Soma_bin : std_logic_vector(4 downto 0);
   	signal meias_soma: std_logic_vector(3 downto 0);
	signal T_somas: std_logic_vector(4 downto 0);

	-- Signal para a subtração
	signal A_bin_sub, B_bin_sub : std_logic_vector(3 downto 0);
	signal sub_comp, sub_comp_prox: std_logic_vector(3 downto 0);
	signal sub_mgn: std_logic;
	signal A_bin_sub2, B_bin_sub2 : std_logic_vector(3 downto 0);
	signal Sub_bin : std_logic_vector(4 downto 0);
   	signal meias_sub: std_logic_vector(3 downto 0);
	signal T_subs: std_logic_vector(4 downto 0);
	
	-- Signal pro complemento de 2
	signal A_bin_compl, B_bin_compl : std_logic_vector(3 downto 0);
	signal compl2_comp, compl2_comp_prox: std_logic_vector(3 downto 0);
	signal compl2_mgn: std_logic;
	signal B_bin_inv: std_logic_vector(3 downto 0);
	signal A_bin_compl2, B_bin_compl2 : std_logic_vector(3 downto 0);
	signal B_compl, B_compl2 : std_logic_vector(4 downto 0);
	signal Sub_compl2: std_logic_vector(4 downto 0);
	signal meias_sub_compl, meias_sub_compl2: std_logic_vector(3 downto 0);
	signal T_soma_compl, T_soma_compl2: std_logic_vector(4 downto 0);
	
	-- Comparador maior ou igual
	signal A_bin_mgn, B_bin_mgn : std_logic_vector(3 downto 0);
	signal mgn_comp, mgn_comp_prox: std_logic_vector(3 downto 0);
	signal maior_ou_igual: std_logic;
	
	signal resultado: std_logic_vector(4 downto 0);
	
    	-- Displpay de 7 segmentos
   	signal a_uni, b_uni, c_uni, d_uni: std_logic; 
   	signal e_dez, f_dez, g_dez, h_dez: std_logic; 
   	
BEGIN

	S00 <= not SA and not SB;
	S01 <= not SA and SB;
	S10 <= SA and not SB;
	S11 <= SA and SB;
	-- ==========================================
	-- 1. CONVERSOR DEC2BIN (ENTRADAS A e B)
	-- ==========================================
	A_bin(3) <= a9 or a8;
   	A_bin(2) <= a4 or a5 or a6 or a7;
   	A_bin(1) <= a2 or a3 or a6 or a7;
   	A_bin(0) <= a1 or a3 or a5 or a7 or a9;

   	B_bin(3) <= b9 or b8;
   	B_bin(2) <= b4 or b5 or b6 or b7;
   	B_bin(1) <= b2 or b3 or b6 or b7;
   	B_bin(0) <= b1 or b3 or b5 or b7 or b9;

	----------------------------------------------------------------------------------------
	-------------------------------------Demultiplex----------------------------------------
	----------------------------------------------------------------------------------------
	
	-- Soma
	A_bin_soma(0) <= A_bin(0) and S00; A_bin_soma(1) <= A_bin(1) and S00;
	A_bin_soma(2) <= A_bin(2) and S00; A_bin_soma(3) <= A_bin(3) and S00;
	
	B_bin_soma(0) <= B_bin(0) and S00; B_bin_soma(1) <= B_bin(1) and S00;
	B_bin_soma(2) <= B_bin(2) and S00; B_bin_soma(3) <= B_bin(3) and S00;

	-- Subtração
	A_bin_sub(0) <= A_bin(0) and S01; A_bin_sub(1) <= A_bin(1) and S01;
	A_bin_sub(2) <= A_bin(2) and S01; A_bin_sub(3) <= A_bin(3) and S01;

	B_bin_sub(0) <= B_bin(0) and S01; B_bin_sub(1) <= B_bin(1) and S01;
	B_bin_sub(2) <= B_bin(2) and S01; B_bin_sub(3) <= B_bin(3) and S01;

	-- Subtração por complemento de 2
	A_bin_compl(0) <= A_bin(0) and S10; A_bin_compl(1) <= A_bin(1) and S10;
	A_bin_compl(2) <= A_bin(2) and S10; A_bin_compl(3) <= A_bin(3) and S10;
	
	B_bin_compl(0) <= B_bin(0) and S10; B_bin_compl(1) <= B_bin(1) and S10;
	B_bin_compl(2) <= B_bin(2) and S10; B_bin_compl(3) <= B_bin(3) and S10;

	-- Maior ou igual
	A_bin_mgn(0) <= A_bin(0) and S11; A_bin_mgn(1) <= A_bin(1) and S11;
	A_bin_mgn(2) <= A_bin(2) and S11; A_bin_mgn(3) <= A_bin(3) and S11;
	
	B_bin_mgn(0) <= B_bin(0) and S11; B_bin_mgn(1) <= B_bin(1) and S11;
	B_bin_mgn(2) <= B_bin(2) and S11; B_bin_mgn(3) <= B_bin(3) and S11;
	
	----------------------------------------------------------------------------------------
	------------------------------Comparador de maior ou igual------------------------------
	----------------------------------------------------------------------------------------
	
	-- O valor da comparação de um bit só deve ser considerado caso algum anterior não
	-- já tenho dado uma resposta, ou seja, caso todos anteriores sejam iguais
	mgn_comp(3) <= not A_bin_mgn(3) and B_bin_mgn(3);
	mgn_comp_prox(3) <= (A_bin_mgn(3) and B_bin_mgn(3)) or (not A_bin_mgn(3) and not B_bin_mgn(3));
	
	mgn_comp(2) <= (not A_bin_mgn(2) and B_bin_mgn(2)) and mgn_comp_prox(3);
	mgn_comp_prox(2) <= (A_bin_mgn(2) and B_bin_mgn(2)) or (not A_bin_mgn(2) and not B_bin_mgn(2));
	
	mgn_comp(1) <= (not A_bin_mgn(1) and B_bin_mgn(1)) and mgn_comp_prox(3) and mgn_comp_prox(2);
	mgn_comp_prox(1) <= (A_bin_mgn(1) and B_bin_mgn(1)) or (not A_bin_mgn(1) and not B_bin_mgn(1));
	
	mgn_comp(0) <= (not A_bin_mgn(0) and B_bin_mgn(0)) and mgn_comp_prox(3) and mgn_comp_prox(2) and mgn_comp_prox(1);

	maior_ou_igual <= not (mgn_comp(3) or mgn_comp(2) or mgn_comp(1) or mgn_comp(0));

	----------------------------------------------------------------------------------------
	--------------------------------------Soma de 4 bits------------------------------------
	----------------------------------------------------------------------------------------
	
	meias_soma(0) <= (not A_bin_soma(0) and '0') or (A_bin_soma(0) and not '0');
	Soma_bin(0) <= (not meias_soma(0) and B_bin_soma(0)) or (meias_soma(0) and not B_bin(0));
	T_somas(1) <= (A_bin_soma(0) and '0') or (meias_soma(0) and B_bin_soma(0));

	meias_soma(1) <= (not A_bin_soma(1) and T_somas(1)) or (A_bin_soma(1) and not T_somas(1));
	Soma_bin(1) <= (not meias_soma(1) and B_bin_soma(1)) or (meias_soma(1) and not B_bin_soma(1));
	T_somas(2) <= (A_bin_soma(1) and T_somas(1)) or (meias_soma(1) and B_bin_soma(1));

	meias_soma(2) <= (not A_bin_soma(2) and T_somas(2)) or (A_bin_soma(2) and not T_somas(2));
	Soma_bin(2) <= (not meias_soma(2) and B_bin_soma(2)) or (meias_soma(2) and not B_bin_soma(2));
	T_somas(3) <= (A_bin_soma(2) and T_somas(2)) or (meias_soma(2) and B_bin_soma(2));

	meias_soma(3) <= (not A_bin_soma(3) and T_somas(3)) or (A_bin_soma(3) and not T_somas(3));
	Soma_bin(3) <= (not meias_soma(3) and B_bin_soma(3)) or (meias_soma(3) and not B_bin_soma(3));
	T_somas(4) <= (A_bin_soma(3) and T_somas(3)) or (meias_soma(3) and B_bin_soma(3));

	Soma_bin(4) <= T_somas(4);
	
	----------------------------------------------------------------------------------------
	--------------------------------------Subtração de 4 bits-------------------------------
	----------------------------------------------------------------------------------------
	
	------ Comparador de maior ou igual
	sub_comp(3) <= not A_bin_sub(3) and B_bin_sub(3);
	sub_comp_prox(3) <= (A_bin_sub(3) and B_bin_sub(3)) or (not A_bin_sub(3) and not B_bin_sub(3));
	
	sub_comp(2) <= (not A_bin_sub(2) and B_bin_sub(2)) and sub_comp_prox(3);
	sub_comp_prox(2) <= (A_bin_sub(2) and B_bin_sub(2)) or (not A_bin_sub(2) and not B_bin_sub(2));
	
	sub_comp(1) <= (not A_bin_sub(1) and B_bin_sub(1)) and sub_comp_prox(3) and sub_comp_prox(2);
	sub_comp_prox(1) <= (A_bin_sub(1) and B_bin_sub(1)) or (not A_bin_sub(1) and not B_bin_sub(1));
	
	sub_comp(0) <= (not A_bin_sub(0) and B_bin_sub(0)) and sub_comp_prox(3) and sub_comp_prox(2) and sub_comp_prox(1);

	sub_mgn <= not (sub_comp(3) or sub_comp(2) or sub_comp(1) or sub_comp(0));

	------ Troca as entradas
	A_bin_sub2(0) <= (A_bin_sub(0) and sub_mgn) or (B_bin_sub(0) and not sub_mgn);
	A_bin_sub2(1) <= (A_bin_sub(1) and sub_mgn) or (B_bin_sub(1) and not sub_mgn);
	A_bin_sub2(2) <= (A_bin_sub(2) and sub_mgn) or (B_bin_sub(2) and not sub_mgn);
	A_bin_sub2(3) <= (A_bin_sub(3) and sub_mgn) or (B_bin_sub(3) and not sub_mgn);

	B_bin_sub2(0) <= (B_bin_sub(0) and sub_mgn) or (A_bin_sub(0) and not sub_mgn);
	B_bin_sub2(1) <= (B_bin_sub(1) and sub_mgn) or (A_bin_sub(1) and not sub_mgn);
	B_bin_sub2(2) <= (B_bin_sub(2) and sub_mgn) or (A_bin_sub(2) and not sub_mgn);
	B_bin_sub2(3) <= (B_bin_sub(3) and sub_mgn) or (A_bin_sub(3) and not sub_mgn);
	
	--- Sub
	meias_sub(0) <= (not A_bin_sub2(0) and '0') or (A_bin_sub2(0) and not '0');
	Sub_bin(0) <= (not meias_sub(0) and B_bin_sub2(0)) or (meias_sub(0) and not B_bin_sub2(0));
	T_subs(1) <= (not A_bin_sub2(0) and '0') or (not meias_sub(0) and B_bin_sub2(0));
	
	meias_sub(1) <= (not A_bin_sub2(1) and T_subs(1)) or (A_bin_sub2(1) and not T_subs(1));
	Sub_bin(1) <= (not meias_sub(1) and B_bin_sub2(1)) or (meias_sub(1) and not B_bin_sub2(1));
	T_subs(2) <= (not A_bin_sub2(1) and T_subs(1)) or (not meias_sub(1) and B_bin_sub2(1));
	
	meias_sub(2) <= (not A_bin_sub2(2) and T_subs(2)) or (A_bin_sub2(2) and not T_subs(2));
	Sub_bin(2) <= (not meias_sub(2) and B_bin_sub2(2)) or (meias_sub(2) and not B_bin_sub2(2));
	T_subs(3) <= (not A_bin_sub2(2) and T_subs(2)) or (not meias_sub(2) and B_bin_sub2(2));
	
	meias_sub(3) <= (not A_bin_sub2(3) and T_subs(3)) or (A_bin_sub2(3) and not T_subs(3));
	Sub_bin(3) <= (not meias_sub(3) and B_bin_sub2(3)) or (meias_sub(3) and not B_bin_sub2(3));
	T_subs(4) <= (not A_bin_sub2(3) and T_subs(3)) or (not meias_sub(3) and B_bin_sub2(3));

	Sub_bin(4) <= T_subs(4);
	
	----------------------------------------------------------------------------------------
	----------------------Subtração por complemento de 2 de 4 bits--------------------------
	----------------------------------------------------------------------------------------
	
	-- Comparador de maior ou igual
	compl2_comp(3) <= not A_bin_compl(3) and B_bin_compl(3);
	compl2_comp_prox(3) <= (A_bin_compl(3) and B_bin_compl(3)) or (not A_bin_compl(3) and not B_bin_compl(3));
	
	compl2_comp(2) <= (not A_bin_compl(2) and B_bin_compl(2)) and compl2_comp_prox(3);
	compl2_comp_prox(2) <= (A_bin_compl(2) and B_bin_compl(2)) or (not A_bin_compl(2) and not B_bin_compl(2));
	
	compl2_comp(1) <= (not A_bin_compl(1) and B_bin_compl(1)) and compl2_comp_prox(3) and compl2_comp_prox(2);
	compl2_comp_prox(1) <= (A_bin_compl(1) and B_bin_compl(1)) or (not A_bin_compl(1) and not B_bin_compl(1));
	
	compl2_comp(0) <= (not A_bin_compl(0) and B_bin_compl(0)) and compl2_comp_prox(3) and compl2_comp_prox(2) and compl2_comp_prox(1);

	compl2_mgn <= not (compl2_comp(3) or compl2_comp(2) or compl2_comp(1) or compl2_comp(0));

	-- Troca as entradas
	A_bin_compl2(0) <= (A_bin_compl(0) and compl2_mgn) or (B_bin_compl(0) and not compl2_mgn);
	A_bin_compl2(1) <= (A_bin_compl(1) and compl2_mgn) or (B_bin_compl(1) and not compl2_mgn);
	A_bin_compl2(2) <= (A_bin_compl(2) and compl2_mgn) or (B_bin_compl(2) and not compl2_mgn);
	A_bin_compl2(3) <= (A_bin_compl(3) and compl2_mgn) or (B_bin_compl(3) and not compl2_mgn);

	B_bin_compl2(0) <= (B_bin_compl(0) and compl2_mgn) or (A_bin_compl(0) and not compl2_mgn);
	B_bin_compl2(1) <= (B_bin_compl(1) and compl2_mgn) or (A_bin_compl(1) and not compl2_mgn);
	B_bin_compl2(2) <= (B_bin_compl(2) and compl2_mgn) or (A_bin_compl(2) and not compl2_mgn);
	B_bin_compl2(3) <= (B_bin_compl(3) and compl2_mgn) or (A_bin_compl(3) and not compl2_mgn);
	
	-- Complemento de 1
	B_bin_inv(0) <= not B_bin_compl2(0);
	B_bin_inv(1) <= not B_bin_compl2(1);
	B_bin_inv(2) <= not B_bin_compl2(2);
	B_bin_inv(3) <= not B_bin_compl2(3);

	-- Complemento de 2
	meias_sub_compl(0) <= (not B_bin_inv(0) and '0') or (B_bin_inv(0) and not '0');
	B_compl(0) <= (not meias_sub_compl(0) and '1') or (meias_sub_compl(0) and not '1');
	T_soma_compl(1) <= (B_bin_inv(0) and '0') or (meias_sub_compl(0) and '1');
	
	meias_sub_compl(1) <= (not B_bin_inv(1) and T_soma_compl(1)) or (B_bin_inv(1) and not T_soma_compl(1));
	B_compl(1) <= (not meias_sub_compl(1) and '0') or (meias_sub_compl(1) and not '0');
	T_soma_compl(2) <= (B_bin_inv(1) and T_soma_compl(1)) or (meias_sub_compl(1) and '0');
	
	meias_sub_compl(2) <= (not B_bin_inv(2) and T_soma_compl(2)) or (B_bin_inv(2) and not T_soma_compl(2));
	B_compl(2) <= (not meias_sub_compl(2) and '0') or (meias_sub_compl(2) and not '0');
	T_soma_compl(3) <= (B_bin_inv(2) and T_soma_compl(2)) or (meias_sub_compl(2) and '0');
	
	meias_sub_compl(3) <= (not B_bin_inv(3) and T_soma_compl(3)) or (B_bin_inv(3) and not T_soma_compl(3));
	B_compl(3) <= (not meias_sub_compl(3) and '0') or (meias_sub_compl(3) and not '0');
	T_soma_compl(4) <= (B_bin_inv(3) and T_soma_compl(3)) or (meias_sub_compl(3) and '0');
	
	B_compl(4) <= T_soma_compl(4);

	-- Soma
	meias_sub_compl2(0) <= (not A_bin_compl2(0) and '0') or (A_bin_compl2(0) and not '0');
	Sub_compl2(0) <= (not meias_sub_compl2(0) and B_compl(0)) or (meias_sub_compl2(0) and not B_compl(0));
	T_soma_compl2(1) <= (A_bin_compl2(0) and '0') or (meias_sub_compl2(0) and B_compl(0));

	meias_sub_compl2(1) <= (not A_bin_compl2(1) and T_soma_compl2(1)) or (A_bin_compl2(1) and not T_soma_compl2(1));
	Sub_compl2(1) <= (not meias_sub_compl2(1) and B_compl(1)) or (meias_sub_compl2(1) and not B_compl(1));
	T_soma_compl2(2) <= (A_bin_compl2(1) and T_soma_compl2(1)) or (meias_sub_compl2(1) and B_compl(1));

	meias_sub_compl2(2) <= (not A_bin_compl2(2) and T_soma_compl2(2)) or (A_bin_compl2(2) and not T_soma_compl2(2));
	Sub_compl2(2) <= (not meias_sub_compl2(2) and B_compl(2)) or (meias_sub_compl2(2) and not B_compl(2));
	T_soma_compl2(3) <= (A_bin_compl2(2) and T_soma_compl2(2)) or (meias_sub_compl2(2) and B_compl(2));

	meias_sub_compl2(3) <= (not A_bin_compl2(3) and T_soma_compl2(3)) or (A_bin_compl2(3) and not T_soma_compl2(3));
	Sub_compl2(3) <= (not meias_sub_compl2(3) and B_compl(3)) or (meias_sub_compl2(3) and not B_compl(3));
	T_soma_compl2(4) <= (A_bin_compl2(3) and T_soma_compl2(3)) or (meias_sub_compl2(3) and B_compl(3));

	Sub_compl2(4) <= '0';

	-- Resultado
	resultado(0) <= Soma_bin(0) or Sub_bin(0) or Sub_compl2(0) or (maior_ou_igual and S11);
	resultado(1) <= Soma_bin(1) or Sub_bin(1) or Sub_compl2(1);
	resultado(2) <= Soma_bin(2) or Sub_bin(2) or Sub_compl2(2);
	resultado(3) <= Soma_bin(3) or Sub_bin(3) or Sub_compl2(3);
	resultado(4) <= Soma_bin(4) or Sub_bin(4) or Sub_compl2(4);

	----------------------------------------------------------------------------------------
	------------------------------Displays das entradas-------------------------------------
	----------------------------------------------------------------------------------------

	A_display(0) <= A_bin_soma(0) or A_bin_sub2(0) or A_bin_compl2(0) or A_bin_mgn(0);
	A_display(1) <= A_bin_soma(1) or A_bin_sub2(1) or A_bin_compl2(1) or A_bin_mgn(1);
	A_display(2) <= A_bin_soma(2) or A_bin_sub2(2) or A_bin_compl2(2) or A_bin_mgn(2);
	A_display(3) <= A_bin_soma(3) or A_bin_sub2(3) or A_bin_compl2(3) or A_bin_mgn(3);
	
	B_display(0) <= B_bin_soma(0) or B_bin_sub2(0) or B_bin_compl2(0) or B_bin_mgn(0);
	B_display(1) <= B_bin_soma(1) or B_bin_sub2(1) or B_bin_compl2(1) or B_bin_mgn(1);
	B_display(2) <= B_bin_soma(2) or B_bin_sub2(2) or B_bin_compl2(2) or B_bin_mgn(2);
	B_display(3) <= B_bin_soma(3) or B_bin_sub2(3) or B_bin_compl2(3) or B_bin_mgn(3);


	E_a0 <= A_display(3) or A_display(1) or not ((not A_display(2) and A_display(0)) or (A_display(2) and not A_display(0)));
	E_b0 <= not A_display(2) or not ((not A_display(1) and A_display(0)) or (A_display(1) and not A_display(0)));
	E_c0 <= A_display(2) or not A_display(1) or A_display(0);
	E_d0 <= A_display(3) or (not A_display(2) and not A_display(0)) or (not A_display(2) and A_display(1)) or (A_display(1) and not A_display(0)) or (A_display(2) and not A_display(1) and A_display(0));
	E_e0 <= (not A_display(2) and not A_display(0)) or (A_display(1) and not A_display(0));
	E_f0 <= A_display(3) or (not A_display(1) and not A_display(0)) or (A_display(2) and not A_display(1)) or (A_display(2) and not A_display(0));
	E_g0 <= A_display(3) or ((not A_display(2) and A_display(1)) or (A_display(2) and not A_display(1))) or (A_display(1) and not A_display(0));
	
	E_a1 <= B_display(3) or B_display(1) or not ((not B_display(2) and B_display(0)) or (B_display(2) and not B_display(0)));
	E_b1 <= not B_display(2) or not ((not B_display(1) and B_display(0)) or (B_display(1) and not B_display(0)));
	E_c1 <= B_display(2) or not B_display(1) or B_display(0);
	E_d1 <= B_display(3) or (not B_display(2) and not B_display(0)) or (not B_display(2) and B_display(1)) or (B_display(1) and not B_display(0)) or (B_display(2) and not B_display(1) and B_display(0));
	E_e1 <= (not B_display(2) and not B_display(0)) or (B_display(1) and not B_display(0));
	E_f1 <= B_display(3) or (not B_display(1) and not B_display(0)) or (B_display(2) and not B_display(1)) or (B_display(2) and not B_display(0));
	E_g1 <= B_display(3) or ((not B_display(1) and B_display(2)) or (B_display(1) and not B_display(2))) or (B_display(1) and not B_display(0));
	
	----------------------------------------------------------------------------------------
	---------------------------------Double Dabbler-----------------------------------------
	----------------------------------------------------------------------------------------
	
	process(resultado) is
	   variable BIN_org: std_logic_vector(4 DOWNTO 0);
	   variable BCD0_org, BCD1_org: std_logic_vector(3 DOWNTO 0);
	   variable BIN_shf: std_logic_vector(4 DOWNTO 0);
	   variable BCD0_shf, BCD1_shf: std_logic_vector(3 DOWNTO 0);
	   variable a, b, c, d, e, f, g, h: std_logic;
	begin
		BIN_org := resultado;
		BCD0_org := "0000";
		BCD1_org := "0000";
		
		for i in 4 downto 0 loop
			a := BCD0_org(3); b := BCD0_org(2);
			c := BCD0_org(1); d := BCD0_org(0);
			
			e := BCD1_org(3); f := BCD1_org(2);
			g := BCD1_org(1); h := BCD1_org(0);
			
			BCD0_shf(3) := ((b and d) or (b and c)) or a;
			BCD0_shf(2) := (b and not c and not d) or (a and d) or (a and c);
			BCD0_shf(1) := (not a and not b and c) or (c and d) or (a and not c and not d) or (a and b and not d);
			BCD0_shf(0) := (not a and not b and d) or (not a and b and c and not d) or (a and not b and not d) or (a and b and d) or (a and not c and not d);
			 
			BCD1_shf(3) := (f and h) or (f and g) or e;
			BCD1_shf(2) := (f and not g and not h) or (e and h) or (e and g);
			BCD1_shf(1) := (not e and not f and g) or (g and h) or (e and not g and not h) or (e and f and not h);
			BCD1_shf(0) := (not e and not f and h) or (not e and f and g and not h) or (e and not f and not h) or (e and f and h) or (e and not g and not h);
			
			BCD0_org := BCD0_shf;
			BCD1_org := BCD1_shf;
			
			BCD1_shf(3) := BCD1_org(2);
			BCD1_shf(2) := BCD1_org(1);
			BCD1_shf(1) := BCD1_org(0);
			BCD1_shf(0) := BCD0_org(3);
			
			BCD0_shf(3) := BCD0_org(2);
			BCD0_shf(2) := BCD0_org(1);
			BCD0_shf(1) := BCD0_org(0);
			BCD0_shf(0) := BIN_org(4);
			
			BIN_shf(4) := BIN_org(3);
			BIN_shf(3) := BIN_org(2);
			BIN_shf(2) := BIN_org(1);
			BIN_shf(1) := BIN_org(0);
			BIN_shf(0) := '0';
			
			BIN_org := BIN_shf;
			BCD0_org := BCD0_shf;
			BCD1_org := BCD1_shf;
		end loop;
         
		a_uni <= BCD0_org(3); b_uni <= BCD0_org(2);
		c_uni <= BCD0_org(1); d_uni <= BCD0_org(0);
		
		e_dez <= BCD1_org(3); f_dez <= BCD1_org(2);
		g_dez <= BCD1_org(1); h_dez <= BCD1_org(0);
	end process;

	-- ==========================================
	-- 4. DECODIFICADORES 7-SEGMENTOS
	-- ==========================================
	S_a0 <= a_uni or c_uni or not ((not b_uni and d_uni) or (b_uni and not d_uni));
	S_b0 <= not b_uni or not ((not c_uni and d_uni) or (c_uni and not d_uni));
	S_c0 <= b_uni or not c_uni or d_uni;
	S_d0 <= a_uni or (not b_uni and not d_uni) or (not b_uni and c_uni) or (c_uni and not d_uni) or (b_uni and not c_uni and d_uni);
	S_e0 <= (not b_uni and not d_uni) or (c_uni and not d_uni);
	S_f0 <= a_uni or (not c_uni and not d_uni) or (b_uni and not c_uni) or (b_uni and not d_uni);
	S_g0 <= a_uni or ((not b_uni and c_uni) or (b_uni and not c_uni)) or (c_uni and not d_uni);
	
	S_a1 <= e_dez or g_dez or not ((not f_dez and h_dez) or (f_dez and not h_dez));
	S_b1 <= not f_dez or not ((not g_dez and h_dez) or (g_dez and not h_dez));
	S_c1 <= f_dez or not g_dez or h_dez;
	S_d1 <= e_dez or (not f_dez and not h_dez) or (not f_dez and g_dez) or (g_dez and not h_dez) or (f_dez and not g_dez and h_dez);
	S_e1 <= (not f_dez and not h_dez) or (g_dez and not h_dez);
	S_f1 <= e_dez or (not g_dez and not h_dez) or (f_dez and not g_dez) or (f_dez and not h_dez);
	S_g1 <= e_dez or ((not g_dez and f_dez) or (g_dez and not f_dez)) or (g_dez and not h_dez);

END Comportamento;
