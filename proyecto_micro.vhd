library ieee;
use ieee.std_logic_1164.all;

entity proyecto_micro is
    port (
        reloj_50mhz   : in  std_logic;
        reinicio_sw   : in  std_logic;
        boton_modo    : in  std_logic;
        interruptores : in  std_logic_vector(9 downto 0);
        dip_bruto     : in  std_logic_vector(7 downto 0);
        leds          : out std_logic_vector(9 downto 0);
        hex0          : out std_logic_vector(6 downto 0);
        hex1          : out std_logic_vector(6 downto 0);
        hex2          : out std_logic_vector(6 downto 0);
        hex3          : out std_logic_vector(6 downto 0)
    );
end entity proyecto_micro;

architecture arch_proyecto_micro of proyecto_micro is

    component detector_boton is
        port (
            reloj         : in  std_logic;
            reinicio      : in  std_logic;
            boton_entrada : in  std_logic;
            modo_memoria  : out std_logic
        );
    end component;

    component unidad_alu is
        port (
            entrada_a     : in  std_logic_vector(7 downto 0);
            entrada_b     : in  std_logic_vector(7 downto 0);
            sel_operacion : in  std_logic_vector(2 downto 0);
            resultado     : out std_logic_vector(7 downto 0);
            banderas      : out std_logic_vector(3 downto 0)
        );
    end component;

    component sistema_memoria is
        port (
            reloj        : in  std_logic;
            reinicio_e0  : in  std_logic;
            escribir     : in  std_logic;
            direccion    : in  std_logic_vector(7 downto 0);
            dato_entrada : in  std_logic_vector(7 downto 0);
            dato_salida  : out std_logic_vector(7 downto 0);
            salida_e0    : out std_logic_vector(7 downto 0)
        );
    end component;

    component deco_hex is
        port (
            entrada_hex : in  std_logic_vector(3 downto 0);
            segmentos   : out std_logic_vector(6 downto 0)
        );
    end component;

    signal reinicio_bajo  : std_logic;
    signal dato_dip       : std_logic_vector(7 downto 0);
    signal modo_memoria   : std_logic;

    signal sel_alu        : std_logic_vector(2 downto 0);
    signal res_alu        : std_logic_vector(7 downto 0);
    signal band_alu       : std_logic_vector(3 downto 0);

    signal hab_escribir   : std_logic;
    signal hab_rein_e0    : std_logic;
    signal dato_mem_sal   : std_logic_vector(7 downto 0);
    signal puerto_e0_sal  : std_logic_vector(7 downto 0);

    signal nibble_hex3    : std_logic_vector(3 downto 0);
    signal nibble_hex2    : std_logic_vector(3 downto 0);
    signal nibble_hex1    : std_logic_vector(3 downto 0);
    signal nibble_hex0    : std_logic_vector(3 downto 0);

    signal leds_comb      : std_logic_vector(9 downto 0);

begin

    -- acondicionamiento de entradas: button2 ya es activo en bajo y dip se invierte por pull-up
    reinicio_bajo <= reinicio_sw;
    dato_dip      <= not dip_bruto;

    -- seleccion de operacion de la alu: "000" suma, "001" resta
    sel_alu <= "001" when (interruptores(8) = '1') else "000";

    -- escritura y reinicio de puerto e0 activos solo cuando estamos en modo memoria
    hab_escribir <= '1' when (modo_memoria = '1' and interruptores(8) = '1') else '0';
    hab_rein_e0  <= '1' when (modo_memoria = '1' and interruptores(9) = '1') else '0';

    u_boton : detector_boton
        port map (
            reloj         => reloj_50mhz,
            reinicio      => reinicio_bajo,
            boton_entrada => boton_modo,
            modo_memoria  => modo_memoria
        );

    u_alu : unidad_alu
        port map (
            entrada_a     => interruptores(7 downto 0),
            entrada_b     => dato_dip,
            sel_operacion => sel_alu,
            resultado     => res_alu,
            banderas      => band_alu
        );

    u_memoria : sistema_memoria
        port map (
            reloj        => reloj_50mhz,
            reinicio_e0  => hab_rein_e0,
            escribir     => hab_escribir,
            direccion    => interruptores(7 downto 0),
            dato_entrada => dato_dip,
            dato_salida  => dato_mem_sal,
            salida_e0    => puerto_e0_sal
        );

    -- multiplexacion combinacional de displays y leds segun el modo activo
    proceso_salida : process (modo_memoria, res_alu, dato_mem_sal, dato_dip,
                              interruptores, band_alu, puerto_e0_sal, hab_escribir)
    begin
        leds_comb <= (others => '0');

        if (modo_memoria = '1') then
            -- modo memoria: hex3..hex2 muestran dato leido, hex1..hex0 muestran direccion
            nibble_hex3 <= dato_mem_sal(7 downto 4);
            nibble_hex2 <= dato_mem_sal(3 downto 0);
            nibble_hex1 <= interruptores(7 downto 4);
            nibble_hex0 <= interruptores(3 downto 0);

            leds_comb(7 downto 0) <= puerto_e0_sal;
            leds_comb(8)          <= hab_escribir;
            leds_comb(9)          <= '1';
        else
            -- modo aritmetico: hex3..hex2 muestran resultado alu, hex1..hex0 muestran operando b
            nibble_hex3 <= res_alu(7 downto 4);
            nibble_hex2 <= res_alu(3 downto 0);
            nibble_hex1 <= dato_dip(7 downto 4);
            nibble_hex0 <= dato_dip(3 downto 0);

            leds_comb(3 downto 0) <= band_alu;
            leds_comb(9)          <= '0';
        end if;
    end process proceso_salida;

    leds <= leds_comb;

    u_hex3 : deco_hex port map (entrada_hex => nibble_hex3, segmentos => hex3);
    u_hex2 : deco_hex port map (entrada_hex => nibble_hex2, segmentos => hex2);
    u_hex1 : deco_hex port map (entrada_hex => nibble_hex1, segmentos => hex1);
    u_hex0 : deco_hex port map (entrada_hex => nibble_hex0, segmentos => hex0);

end architecture arch_proyecto_micro;