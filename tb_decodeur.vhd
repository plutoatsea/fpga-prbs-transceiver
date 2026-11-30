library ieee;
use ieee.std_logic_1164.all;

entity tb_decodeur is
end tb_decodeur;

architecture test of tb_decodeur is
    signal clk_tb  : std_logic := '0';
    signal seq_tb  : std_logic := '0';
    signal s_tb    : std_logic := '0';
    signal a_tb, b_tb, c_tb : std_logic;
    
    -- SIGNAL POUR L'AFFICHAGE DANS LE CHRONOGRAMME (25 caractères)
    signal nom_test : string(1 to 25) := (others => ' ');
    
    signal simulation_terminee : boolean := false;
    constant period : time := 20 ns;

begin
    UUT: entity work.decodeur
        port map (clock => clk_tb, seq => seq_tb, s => s_tb, a => a_tb, b => b_tb, c => c_tb);

    clk_process : process
    begin
        while not simulation_terminee loop
            clk_tb <= '0'; wait for period/2;
            clk_tb <= '1'; wait for period/2;
        end loop;
        wait;
    end process;

    stim_proc: process
        -- Procédure mise à jour pour mettre à jour le signal nom_test
        procedure tester_sequence(
            constant seq_bits : in std_logic_vector; 
            constant expected_cba : in std_logic_vector(2 downto 0);
            constant msg : in string
        ) is
            variable msg_padded : string(1 to 25) := (others => ' ');
        begin
            -- Préparation du nom du test pour l'affichage
            msg_padded(1 to msg'length) := msg;
            nom_test <= msg_padded;

            -- Reset
            seq_tb <= '0'; s_tb <= '0';
            wait for period * 2;
            
            -- Début test
            seq_tb <= '1';
            wait until falling_edge(clk_tb);
            
            for i in seq_bits'range loop
                s_tb <= seq_bits(i);
                wait for period;
            end loop;
            
            wait until falling_edge(clk_tb);
            
            assert (c_tb = expected_cba(2) and b_tb = expected_cba(1) and a_tb = expected_cba(0))
                report "ERREUR : " & msg severity error;
        end procedure;

    begin
        -- Initialisation
        nom_test <= "INITIALISATION           ";
        seq_tb <= '1'; s_tb <= '0';
        wait for 40 ns;

        -- --- TOUS LES CAS DE LA FIGURE 3 ---
        tester_sequence("000",       "000", "CAS 000 (S=000)");
        tester_sequence("0010",      "001", "CAS 001 (S=0010)");
        tester_sequence("00110",     "010", "CAS 010 (S=00110)");
        tester_sequence("001110",    "011", "CAS 011 (S=001110)");
        tester_sequence("0011110",   "100", "CAS 100 (S=0011110)");
        tester_sequence("00111110",  "101", "CAS 101 (S=00111110)");
        tester_sequence("1",         "110", "CAS 110 (S=1...)");
        tester_sequence("01",        "110", "CAS 110 (S=01...)");
        tester_sequence("00111111",  "110", "CAS 110 (S=00111111)");

        nom_test <= "TESTS TERMINES           ";
        simulation_terminee <= true;
        wait;
    end process;

end test;
