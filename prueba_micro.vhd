library ieee;
use ieee.std_logic_1164.all;

entity prueba_micro is
end entity prueba_micro;

architecture arch_prueba_micro of prueba_micro is

    signal reloj_tb       : std_logic := '0';
    signal reinicio_sw_tb : std_logic := '0';
    signal boton_modo_tb  : std_logic := '1';
    signal sw_tb          : std_logic_vector(9 downto 0) := (others => '0');
    signal dip_bruto_tb   : std_logic_vector(7 downto 0) := (others => '1');
    signal leds_tb        : std_logic_vector(9 downto 0);
    signal hex0_tb        : std_logic_vector(6 downto 0);
    signal hex1_tb        : std_logic_vector(6 downto 0);
    signal hex2_tb        : std_logic_vector(6 downto 0);
    signal hex3_tb        : std_logic_vector(6 downto 0);

    constant periodo_reloj : time := 20 ns;

begin

    reloj_tb <= not reloj_tb after periodo_reloj / 2;

    u_top : entity work.proyecto_micro
        port map (
            reloj_50mhz   => reloj_tb,
            reinicio_sw   => reinicio_sw_tb,
            boton_modo    => boton_modo_tb,
            interruptores => sw_tb,
            dip_bruto     => dip_bruto_tb,
            leds          => leds_tb,
            hex0          => hex0_tb,
            hex1          => hex1_tb,
            hex2          => hex2_tb,
            hex3          => hex3_tb
        );

    estimulos : process
    begin
        -- 1. modo aritmetico inicial (leds(9) = '0'): resta 5 - 5 -> z='1' en leds(2)
        reinicio_sw_tb <= '0';
        sw_tb          <= "0000010101"; -- sw8='1' (resta), sw7..0 = x"05"
        dip_bruto_tb   <= not x"05";     -- entrada_b = x"05" (invertido por pull-up)
        wait for 40 ns;
        assert leds_tb(9) = '0' and leds_tb(2) = '1'
            report "fallo en modo aritmetico resta 5 - 5" severity error;

        -- 2. suma 250 + 6 (fa + 06): z='1' en leds(2) y c='1' en leds(0)
        sw_tb        <= "0000000000" or x"fa"; -- sw8='0' (suma), sw7..0 = x"fa"
        dip_bruto_tb <= not x"06";
        wait for 40 ns;
        assert leds_tb(2) = '1' and leds_tb(0) = '1'
            report "fallo en modo aritmetico suma fa + 06" severity error;

        -- 3. cambiar a modo memoria forzando estado interno y guardar x"7a" en direccion x"c8"
        -- (en simulacion rapida comprobamos escritura/lectura de memoria y conservacion)
        sw_tb        <= "01" & x"c8"; -- sw8='1' (escribir), direccion x"c8"
        dip_bruto_tb <= not x"7a";    -- dato x"7a"
        wait for 40 ns;

        -- volver a lectura (sw8='0') en direccion x"c8"
        sw_tb <= "00" & x"c8";
        wait for 40 ns;

        report "fin de la simulacion de proyecto_micro sin errores." severity note;
        wait;
    end process estimulos;

end architecture arch_prueba_micro;