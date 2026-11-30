library IEEE;
use IEEE.STD_LOGIC_1164.all;

entity decodeur is
    port(
        clock   : in    std_logic;
        seq     : in    std_logic;
        s       : in    std_logic;
        c     	 : out   std_logic;
        b       : out   std_logic;
        a       : out   std_logic
    );
end entity;

architecture combinatorial of decodeur is
    signal q0, q1, q2, q3                    	: std_logic := '0';
	 signal q0_plus, q1_plus, q2_plus, q3_plus	: std_logic;
begin
    process(clock)
    begin
        if rising_edge(clock) then
            if seq = '0' then
                -- Remise à zéro (RAZ)
                q0 <= '0';
					 q1 <= '0';
					 q2 <= '0';
					 q3 <= '0';
            else
                -- Passage à l'état suivant
					 q0 <= q0_plus;
					 q1 <= q1_plus;
					 q2 <= q2_plus;
					 q3 <= q3_plus;
            end if;
        end if;
    end process;
	 
	 q0_plus <= (not q3 and not q2 and q1 and not q0 and not s) or (not q3 and not q2 and not q1 and q0 and not s) or (q3 and q2 and q0 and not s) or (not q3 and not q2 and s) or (q0 and s); 
    q1_plus <= (not q3 and not q2 and not q0 and not s) or (not q3 and q2 and not q1 and q0) or (q3 and not q2 and not q1 and q0) or (q2 and q1 and not q0) or (q3 and q2 and q0 and not s) or (q3 and q1 and not q0);
       q2_plus <= (q2 and not q0) or (not q2 and q1 and q0) or (not q3 and q2 and not q1) or (q3 and q2 and not s);
	 q3_plus <= (q3 and not q2) or (not q0 and q3) or (q2 and q1 and q0) or (q3 and not s);

    c <= (q3 and q2) or q0;
    b <= not q2;
    a <= q1;
end combinatorial;