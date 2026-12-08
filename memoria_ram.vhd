library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity memoria_ram is
    port (
        reloj        : in  std_logic;
        direccion    : in  std_logic_vector(7 downto 0);
        dato_entrada : in  std_logic_vector(7 downto 0);
        escribir     : in  std_logic;
        hab          : in  std_logic;
        dato_salida  : out std_logic_vector(7 downto 0)
    );
end entity memoria_ram;

architecture arch_memoria_ram of memoria_ram is

    type tipo_ram is array (0 to 95) of std_logic_vector(7 downto 0);
    signal ram : tipo_ram := (others => (others => '0'));

begin

    -- lectura y escritura sincrona de la ram de 96x8 (direcciones 80 a df)
    proceso_ram : process (reloj)
        variable dir_uns    : unsigned(7 downto 0);
        variable idx_entero : integer range 0 to 95;
    begin
        if (reloj'event and reloj = '1') then
            dir_uns    := unsigned(direccion);
            idx_entero := to_integer(dir_uns - x"80") mod 96;

            if (hab = '1') then
                if (escribir = '1') then
                    ram(idx_entero) <= dato_entrada;
                    dato_salida     <= dato_entrada;
                else
                    dato_salida <= ram(idx_entero);
                end if;
            else
                dato_salida <= x"00";
            end if;
        end if;
    end process proceso_ram;

end architecture arch_memoria_ram;