library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity memoria_rom is
    port (
        reloj       : in  std_logic;
        direccion   : in  std_logic_vector(7 downto 0);
        hab         : in  std_logic;
        dato_salida : out std_logic_vector(7 downto 0)
    );
end entity memoria_rom;

architecture arch_memoria_rom of memoria_rom is

    type tipo_rom is array (0 to 127) of std_logic_vector(7 downto 0);

    constant contenido_rom : tipo_rom := (
        0      => x"86",
        1      => x"aa",
        2      => x"96",
        3      => x"e0",
        4      => x"20",
        5      => x"00",
        others => x"00"
    );

begin

    -- lectura sincrona de la rom de 128x8 (direcciones 00 a 7f)
    proceso_rom : process (reloj)
        variable dir_entera : integer range 0 to 127;
    begin
        if (reloj'event and reloj = '1') then
            if (hab = '1') then
                dir_entera  := to_integer(unsigned(direccion(6 downto 0)));
                dato_salida <= contenido_rom(dir_entera);
            else
                dato_salida <= x"00";
            end if;
        end if;
    end process proceso_rom;

end architecture arch_memoria_rom;