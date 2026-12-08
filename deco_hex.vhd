library ieee;
use ieee.std_logic_1164.all;

entity deco_hex is
    port (
        entrada_hex : in  std_logic_vector(3 downto 0);
        segmentos   : out std_logic_vector(6 downto 0)
    );
end entity deco_hex;

architecture arch_deco_hex of deco_hex is
begin

    -- decodificador combinacional hexadecimal (0-9, a-f) para display anodo comun
    proceso_deco_hex : process (entrada_hex)
    begin
        case entrada_hex is
            when "0000" => segmentos <= "0000001"; -- 0
            when "0001" => segmentos <= "1001111"; -- 1
            when "0010" => segmentos <= "0010010"; -- 2
            when "0011" => segmentos <= "0000110"; -- 3
            when "0100" => segmentos <= "1001100"; -- 4
            when "0101" => segmentos <= "0100100"; -- 5
            when "0110" => segmentos <= "0100000"; -- 6
            when "0111" => segmentos <= "0001111"; -- 7
            when "1000" => segmentos <= "0000000"; -- 8
            when "1001" => segmentos <= "0000100"; -- 9
            when "1010" => segmentos <= "0001000"; -- a
            when "1011" => segmentos <= "1100000"; -- b
            when "1100" => segmentos <= "0110001"; -- c
            when "1101" => segmentos <= "1000010"; -- d
            when "1110" => segmentos <= "0110000"; -- e
            when "1111" => segmentos <= "0111000"; -- f
            when others => segmentos <= "1111111";
        end case;
    end process proceso_deco_hex;

end architecture arch_deco_hex;