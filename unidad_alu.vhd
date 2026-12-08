library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity unidad_alu is
    port (
        entrada_a     : in  std_logic_vector(7 downto 0);
        entrada_b     : in  std_logic_vector(7 downto 0);
        sel_operacion : in  std_logic_vector(2 downto 0);
        resultado     : out std_logic_vector(7 downto 0);
        banderas      : out std_logic_vector(3 downto 0)
    );
end entity unidad_alu;

architecture arch_unidad_alu of unidad_alu is
begin

    -- proceso combinacional de suma y resta de 8 bits con calculo de 9 bits
    proceso_alu : process (entrada_a, entrada_b, sel_operacion)
        variable res_var    : std_logic_vector(7 downto 0);
        variable band_var   : std_logic_vector(3 downto 0);
        variable suma_uns   : unsigned(8 downto 0);
        variable resta_uns  : unsigned(8 downto 0);
        variable op_a_9     : unsigned(8 downto 0);
        variable op_b_9     : unsigned(8 downto 0);
    begin
        -- valores por defecto para evitar latches involuntarios
        res_var   := (others => '0');
        band_var  := (others => '0');
        suma_uns  := (others => '0');
        resta_uns := (others => '0');
        op_a_9    := unsigned('0' & entrada_a);
        op_b_9    := unsigned('0' & entrada_b);

        case sel_operacion is
            when "000" =>
                -- suma: entrada_a + entrada_b
                suma_uns := op_a_9 + op_b_9;
                res_var  := std_logic_vector(suma_uns(7 downto 0));

                -- bandera n (negativo): bit de signo del resultado
                band_var(3) := res_var(7);

                -- bandera z (cero): '1' si el resultado de 8 bits es cero
                if (res_var = x"00") then
                    band_var(2) := '1';
                else
                    band_var(2) := '0';
                end if;

                -- bandera v (desbordamiento con signo): pos+pos=neg o neg+neg=pos
                if ((entrada_a(7) = '0' and entrada_b(7) = '0' and res_var(7) = '1') or
                    (entrada_a(7) = '1' and entrada_b(7) = '1' and res_var(7) = '0')) then
                    band_var(1) := '1';
                else
                    band_var(1) := '0';
                end if;

                -- bandera c (acarreo sin signo): bit 8 de la suma extendida
                band_var(0) := suma_uns(8);

            when "001" =>
                -- resta: entrada_a - entrada_b
                resta_uns := op_a_9 - op_b_9;
                res_var   := std_logic_vector(resta_uns(7 downto 0));

                -- bandera n (negativo): bit de signo del resultado
                band_var(3) := res_var(7);

                -- bandera z (cero): '1' si el resultado de 8 bits es cero
                if (res_var = x"00") then
                    band_var(2) := '1';
                else
                    band_var(2) := '0';
                end if;

                -- bandera v (desbordamiento con signo): pos-neg=neg o neg-pos=pos
                if ((entrada_a(7) = '0' and entrada_b(7) = '1' and res_var(7) = '1') or
                    (entrada_a(7) = '1' and entrada_b(7) = '0' and res_var(7) = '0')) then
                    band_var(1) := '1';
                else
                    band_var(1) := '0';
                end if;

                -- bandera c (prestamo / borrow): '1' cuando entrada_b > entrada_a
                band_var(0) := resta_uns(8);

            when others =>
                res_var  := (others => '0');
                band_var := (others => '0');
        end case;

        resultado <= res_var;
        banderas  <= band_var;
    end process proceso_alu;

end architecture arch_unidad_alu;