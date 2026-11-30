library IEEE;
use IEEE.STD_LOGIC_1164.all;

entity recepteur is
    port(
        clock   : in    std_logic;
        seq     : in    std_logic;
        s       : in    std_logic;
        c       : out   std_logic;
        b       : out   std_logic;
        a       : out   std_logic
    );
end entity;

architecture behavioral of recepteur is
    type state_type is (INIT, T1, T2_11, 
                        T3_111, T3_110, 
                        T4_1111, T4_1110, T4_1100, T4_1101,
                        T5_11111, T5_11110, T5_11100, T5_11101, T5_11001, T5_11000, T5_11010,
                        DONE_000, DONE_001, DONE_010, DONE_011, DONE_100, DONE_101, DONE_110,
                        ERR_TX);
    signal current_state, next_state : state_type;
begin

    -- Registre d'état
    process(clock)
    begin
        if rising_edge(clock) then
            if seq = '0' then current_state <= INIT;
            else current_state <= next_state;
            end if;
        end if;
    end process;

    -- Logique de transition (Arbre de décision 6-bits)
    process(current_state, s)
    begin
        case current_state is
            when INIT =>
                if s = '1' then next_state <= T1; else next_state <= ERR_TX; end if;

            when T1 => -- Reçu "1"
                if s = '1' then next_state <= T2_11; else next_state <= ERR_TX; end if; -- 10 est invalide

            when T2_11 => -- Reçu "11"
                if s = '1' then next_state <= T3_111; 
                else next_state <= T3_110; end if;
            
            when T3_111 => -- Reçu "111"
                if s = '1' then next_state <= T4_1111; 
                else next_state <= T4_1110; end if;

            when T3_110 => -- Reçu "110"
                if s = '0' then next_state <= T4_1100; 
                else next_state <= T4_1101; end if;

            -- ÉTAPE 4 bits -> 5 bits
            when T4_1111 => 
                if s = '1' then next_state <= T5_11111; else next_state <= T5_11110; end if;
            when T4_1110 => 
                if s = '0' then next_state <= T5_11100; else next_state <= T5_11101; end if;
            when T4_1100 => 
                if s = '1' then next_state <= T5_11001; else next_state <= T5_11000; end if;
            when T4_1101 => 
                if s = '0' then next_state <= T5_11010; else next_state <= ERR_TX; end if;

            -- ÉTAPE 5 bits -> VALIDATION 6ème BIT
            when T5_11111 => if s = '1' then next_state <= DONE_000; else next_state <= ERR_TX; end if; -- 111111
            when T5_11110 => if s = '0' then next_state <= DONE_100; else next_state <= ERR_TX; end if; -- 111100
            when T5_11100 => if s = '0' then next_state <= DONE_010; else next_state <= ERR_TX; end if; -- 111000
            when T5_11101 => if s = '1' then next_state <= DONE_110; else next_state <= ERR_TX; end if; -- 111011
            when T5_11001 => if s = '1' then next_state <= DONE_001; else next_state <= ERR_TX; end if; -- 110011
            when T5_11000 => if s = '0' then next_state <= DONE_101; else next_state <= ERR_TX; end if; -- 110000
            when T5_11010 => if s = '0' then next_state <= DONE_011; else next_state <= ERR_TX; end if; -- 110100

            when DONE_000 | DONE_001 | DONE_010 | DONE_011 | DONE_100 | DONE_101 | DONE_110 | ERR_TX =>
                next_state <= current_state;
            when others => next_state <= ERR_TX;
        end case;
    end process;

    -- Logique de sortie (CBA)
    process(current_state)
    begin
        case current_state is
            when DONE_000 => c<='0'; b<='0'; a<='0';
            when DONE_001 => c<='0'; b<='0'; a<='1';
            when DONE_010 => c<='0'; b<='1'; a<='0';
            when DONE_011 => c<='0'; b<='1'; a<='1';
            when DONE_100 => c<='1'; b<='0'; a<='0';
            when DONE_101 => c<='1'; b<='0'; a<='1';
            when DONE_110 => c<='1'; b<='1'; a<='0';
            when ERR_TX   => c<='1'; b<='1'; a<='1'; -- Erreur transmission
            when others   => c<='0'; b<='0'; a<='0';
        end case;
    end process;
end behavioral;
