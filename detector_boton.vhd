library ieee;
use ieee.std_logic_1164.all;

entity detector_boton is
    port (
        reloj         : in  std_logic;
        reinicio      : in  std_logic;
        boton_entrada : in  std_logic;
        modo_memoria  : out std_logic
    );
end entity detector_boton;

architecture arch_detector_boton of detector_boton is

    -- 500,000 ciclos a 50 mhz equivalen a 10 ms de antirrebote
    constant ciclos_antirrebote : integer := 500000;

    signal sync_1, sync_2    : std_logic := '1';
    signal boton_estable     : std_logic := '1';
    signal boton_previo      : std_logic := '1';
    signal contador_rebote   : integer range 0 to 500000 := 0;
    signal pulso_pulsacion   : std_logic;
    signal estado_modo       : std_logic := '0';

begin

    -- sincronizador de dos etapas y filtro antirrebote para pulsador activo en bajo
    proceso_antirrebote : process (reloj, reinicio)
    begin
        if (reinicio = '0') then
            sync_1          <= '1';
            sync_2          <= '1';
            boton_estable   <= '1';
            contador_rebote <= 0;
        elsif (reloj'event and reloj = '1') then
            sync_1 <= boton_entrada;
            sync_2 <= sync_1;

            if (sync_2 = boton_estable) then
                contador_rebote <= 0;
            else
                if (contador_rebote >= ciclos_antirrebote - 1) then
                    boton_estable   <= sync_2;
                    contador_rebote <= 0;
                else
                    contador_rebote <= contador_rebote + 1;
                end if;
            end if;
        end if;
    end process proceso_antirrebote;

    -- registro del estado previo y conmutacion de modo en flanco de bajada estable ('1' -> '0')
    proceso_modo : process (reloj, reinicio)
    begin
        if (reinicio = '0') then
            boton_previo <= '1';
            estado_modo  <= '0';
        elsif (reloj'event and reloj = '1') then
            boton_previo <= boton_estable;
            if (pulso_pulsacion = '1') then
                estado_modo <= not estado_modo;
            end if;
        end if;
    end process proceso_modo;

    -- pulso de un ciclo cuando el boton estable pasa de '1' (suelto) a '0' (presionado)
    pulso_pulsacion <= '1' when (boton_previo = '1' and boton_estable = '0') else '0';
    modo_memoria    <= estado_modo;

end architecture arch_detector_boton;