library ieee;
use ieee.std_logic_1164.all;

entity prueba_memoria is
end entity prueba_memoria;

architecture arch_prueba_memoria of prueba_memoria is

    signal reloj_tb        : std_logic := '0';
    signal reinicio_e0_tb  : std_logic := '0';
    signal escribir_tb     : std_logic := '0';
    signal direccion_tb    : std_logic_vector(7 downto 0) := (others => '0');
    signal dato_entrada_tb : std_logic_vector(7 downto 0) := (others => '0');
    signal dato_salida_tb  : std_logic_vector(7 downto 0);
    signal salida_e0_tb    : std_logic_vector(7 downto 0);

    constant periodo_reloj : time := 20 ns;

begin

    reloj_tb <= not reloj_tb after periodo_reloj / 2;

    u_mem : entity work.sistema_memoria
        port map (
            reloj        => reloj_tb,
            reinicio_e0  => reinicio_e0_tb,
            escribir     => escribir_tb,
            direccion    => direccion_tb,
            dato_entrada => dato_entrada_tb,
            dato_salida  => dato_salida_tb,
            salida_e0    => salida_e0_tb
        );

    estimulos : process
    begin
        -- 1. buscar en rom (direccion 00 -> x"86")
        escribir_tb  <= '0';
        direccion_tb <= x"00";
        wait until rising_edge(reloj_tb);
        wait for 5 ns;
        assert dato_salida_tb = x"86"
            report "fallo al leer rom en direccion 00" severity error;

        -- 2. almacenar x"7a" en ram (direccion c8)
        direccion_tb    <= x"c8";
        dato_entrada_tb <= x"7a";
        escribir_tb     <= '1';
        wait until rising_edge(reloj_tb);
        wait for 5 ns;

        -- buscar x"7a" en ram (direccion c8)
        escribir_tb <= '0';
        wait until rising_edge(reloj_tb);
        wait for 5 ns;
        assert dato_salida_tb = x"7a"
            report "fallo al buscar dato x7a en ram c8" severity error;

        -- 3. almacenar x"55" en puerto e0 y luego reiniciar e0
        direccion_tb    <= x"e0";
        dato_entrada_tb <= x"55";
        escribir_tb     <= '1';
        wait until rising_edge(reloj_tb);
        wait for 5 ns;
        assert salida_e0_tb = x"55"
            report "fallo al escribir en puerto e0" severity error;

        escribir_tb    <= '0';
        reinicio_e0_tb <= '1';
        wait until rising_edge(reloj_tb);
        wait for 5 ns;
        reinicio_e0_tb <= '0';
        assert salida_e0_tb = x"00"
            report "fallo al reiniciar puerto e0" severity error;

        -- 4. direccion fuera de rango (ff) -> debe entregar x"00"
        direccion_tb <= x"ff";
        wait until rising_edge(reloj_tb);
        wait for 5 ns;
        assert dato_salida_tb = x"00"
            report "fallo en direccion fuera de rango ff" severity error;

        report "fin de la simulacion de sistema_memoria sin errores." severity note;
        wait;
    end process estimulos;

end architecture arch_prueba_memoria;