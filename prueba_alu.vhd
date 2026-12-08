library ieee;
use ieee.std_logic_1164.all;

entity prueba_alu is
end entity prueba_alu;

architecture arch_prueba_alu of prueba_alu is

    signal ent_a_tb : std_logic_vector(7 downto 0) := (others => '0');
    signal ent_b_tb : std_logic_vector(7 downto 0) := (others => '0');
    signal sel_tb   : std_logic_vector(2 downto 0) := "000";
    signal res_tb   : std_logic_vector(7 downto 0);
    signal band_tb  : std_logic_vector(3 downto 0);

begin

    u_alu : entity work.unidad_alu
        port map (
            entrada_a     => ent_a_tb,
            entrada_b     => ent_b_tb,
            sel_operacion => sel_tb,
            resultado     => res_tb,
            banderas      => band_tb
        );

    estimulos : process
    begin
        -- caso 1: resta 5 - 5 -> resultado x"00", z='1', c='0' ("0100")
        sel_tb   <= "001";
        ent_a_tb <= x"05";
        ent_b_tb <= x"05";
        wait for 20 ns;
        assert res_tb = x"00" and band_tb = "0100"
            report "fallo en resta 5 - 5" severity error;

        -- caso 2: suma 250 + 6 (x"fa" + x"06") -> resultado x"00", z='1', c='1' ("0101")
        sel_tb   <= "000";
        ent_a_tb <= x"fa";
        ent_b_tb <= x"06";
        wait for 20 ns;
        assert res_tb = x"00" and band_tb = "0101"
            report "fallo en suma fa + 06" severity error;

        -- caso 3: resta con prestamo 3 - 5 -> resultado x"fe", n='1', c='1' ("1001")
        sel_tb   <= "001";
        ent_a_tb <= x"03";
        ent_b_tb <= x"05";
        wait for 20 ns;
        assert res_tb = x"fe" and band_tb(3) = '1' and band_tb(0) = '1'
            report "fallo en resta con prestamo 3 - 5" severity error;

        -- caso 4: suma con desbordamiento con signo 127 + 1 (x"7f" + x"01") -> v='1', n='1'
        sel_tb   <= "000";
        ent_a_tb <= x"7f";
        ent_b_tb <= x"01";
        wait for 20 ns;
        assert res_tb = x"80" and band_tb(1) = '1' and band_tb(3) = '1'
            report "fallo en suma overflow 7f + 01" severity error;

        report "fin de la simulacion de unidad_alu sin errores." severity note;
        wait;
    end process estimulos;

end architecture arch_prueba_alu;