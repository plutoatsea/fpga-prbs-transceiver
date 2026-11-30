library ieee;
use ieee.std_logic_1164.all;

entity tb_recepteur is
end tb_recepteur;

architecture test of tb_recepteur is
    signal clk_tb  : std_logic := '0';
    signal seq_tb  : std_logic := '0';
    signal s_tb    : std_logic := '0';
    signal a_tb, b_tb, c_tb : std_logic;
    
    -- Signal pour l'affichage dans le chronogramme
    signal nom_test : string(1 to 25) := (others => ' ');
    
    signal simulation_terminee : boolean := false;
    constant period : time := 20 ns;

begin
    -- Instanciation de ton récepteur
    UUT: entity work.recepteur
        port map (clock => clk_tb, seq => seq_tb, s => s_tb, a => a_tb, b => b_tb, c => c_tb);

    -- Générateur d'horloge
    clk_process : process
    begin
        while not simulation_terminee loop
            clk_tb <= '0'; wait for period/2;
            clk_tb <= '1'; wait for period/2;
        end loop;
        wait;
    end process;

    stim_proc: process
        -- Procédure pour automatiser l'envoi des 6 bits PRBS
        procedure tester_prbs(
            constant prbs_bits : in std_logic_vector(0 to 5); 
            constant expected_cba : in std_logic_vector(2 downto 0);
            constant msg : in string
        ) is
            variable msg_padded : string(1 to 25) := (others => ' ');
        begin
            msg_padded(1 to msg'length) := msg;
            nom_test <= msg_padded;

            -- Reset (SEQ=0)
            seq_tb <= '0'; s_tb <= '0';
            wait for period * 2;
            
            -- Début de transmission (SEQ=1)
            seq_tb <= '1';
            wait until falling_edge(clk_tb);
            
            -- Envoi des 6 bits de la séquence PRBS
            for i in 0 to 5 loop
                s_tb <= prbs_bits(i);
                wait for period;
            end loop;
            
            -- Stabilisation
            wait for period * 2;
            
            -- Vérification du résultat Moore
            assert (c_tb = expected_cba(2) and b_tb = expected_cba(1) and a_tb = expected_cba(0))
                report "ERREUR sur " & msg & " : Attendu " & 
                       std_logic'image(expected_cba(2)) & std_logic'image(expected_cba(1)) & std_logic'image(expected_cba(0))
                severity error;
        end procedure;

    begin
        -- Attente initiale
        nom_test <= "INITIALISATION           ";
        wait for 40 ns;

        -- --- TESTS BASÉS SUR LA FIGURE 10 ET TES CALCULS ---
        -- Format : tester_prbs("SéquencePRBS", "CodeCBA", "Message")
        
        tester_prbs("111111", "000", "PRBS 000 (111111)");
        tester_prbs("110011", "001", "PRBS 001 (110011)");
        tester_prbs("111000", "010", "PRBS 010 (111000)");
        tester_prbs("110100", "011", "PRBS 011 (110100)");
        tester_prbs("111100", "100", "PRBS 100 (111100)");
        
        -- Tes deux codes manquants
        tester_prbs("110000", "101", "PRBS 101 (110000)");
        tester_prbs("111011", "110", "PRBS 110 (111011)");

        -- --- TESTS D'ERREURS (Action 5.3) ---
        tester_prbs("011111", "111", "ERR: START BIT 0      ");
        tester_prbs("101111", "111", "ERR: SECOND BIT 0     ");
        tester_prbs("111110", "111", "ERR: BIT FINAL FAUX   ");

        nom_test <= "TESTS TERMINES           ";
        simulation_terminee <= true;
        wait;
    end process;

end test;
