library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity sistema_memoria is
    port (
        reloj        : in  std_logic;
        reinicio_e0  : in  std_logic;
        escribir     : in  std_logic;
        direccion    : in  std_logic_vector(7 downto 0);
        dato_entrada : in  std_logic_vector(7 downto 0);
        dato_salida  : out std_logic_vector(7 downto 0);
        salida_e0    : out std_logic_vector(7 downto 0)
    );
end entity sistema_memoria;

architecture arch_sistema_memoria of sistema_memoria is

    signal hab_rom       : std_logic;
    signal hab_ram       : std_logic;
    signal hab_puerto_e0 : std_logic;

    signal dato_rom      : std_logic_vector(7 downto 0);
    signal dato_ram      : std_logic_vector(7 downto 0);
    signal reg_e0        : std_logic_vector(7 downto 0) := (others => '0');

begin

    -- decodificacion de rangos del mapa de memoria (rom: 00-7f, ram: 80-df, puerto: e0)
    hab_rom       <= '1' when (unsigned(direccion) <= x"7f") else '0';
    hab_ram       <= '1' when (unsigned(direccion) >= x"80" and unsigned(direccion) <= x"df") else '0';
    hab_puerto_e0 <= '1' when (direccion = x"e0") else '0';

    -- instancia de memoria rom sincrona 128x8
    u_rom : entity work.memoria_rom
        port map (
            reloj       => reloj,
            direccion   => direccion,
            hab         => hab_rom,
            dato_salida => dato_rom
        );

    -- instancia de memoria ram sincrona 96x8
    u_ram : entity work.memoria_ram
        port map (
            reloj        => reloj,
            direccion    => direccion,
            dato_entrada => dato_entrada,
            escribir     => escribir,
            hab          => hab_ram,
            dato_salida  => dato_ram
        );

    -- registro sincrono del puerto de salida en la direccion e0
    proceso_puerto_e0 : process (reloj)
    begin
        if (reloj'event and reloj = '1') then
            if (reinicio_e0 = '1') then
                reg_e0 <= (others => '0');
            elsif (hab_puerto_e0 = '1' and escribir = '1') then
                reg_e0 <= dato_entrada;
            end if;
        end if;
    end process proceso_puerto_e0;

    -- multiplexor combinacional de lectura (buscar dato)
    proceso_mux_lectura : process (direccion, dato_rom, dato_ram, reg_e0)
    begin
        if (unsigned(direccion) <= x"7f") then
            dato_salida <= dato_rom;
        elsif (unsigned(direccion) >= x"80" and unsigned(direccion) <= x"df") then
            dato_salida <= dato_ram;
        elsif (direccion = x"e0") then
            dato_salida <= reg_e0;
        else
            dato_salida <= x"00";
        end if;
    end process proceso_mux_lectura;

    salida_e0 <= reg_e0;

end architecture arch_sistema_memoria;