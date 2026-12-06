# BLFS · El aspecto de Windows 11, para todo el sistema (fase D). Se ejecuta DENTRO del LFS, después de LightDM, los
# temas Fluent, la letra Selawik, Whisker Menu, Docklike y xfdesktop@3.
#
# Todo va en los valores POR DEFECTO del sistema (/etc/xdg y /usr/share), no en la carpeta de un usuario: así lo ven
# todos los usuarios, también los que se creen mañana, y cada uno lo puede cambiar luego a su gusto (lo suyo se guarda
# en ~/.config y manda sobre esto). Es como lo hacen las distribuciones (Xubuntu, por ejemplo). Xfce guarda sus
# ajustes en xfconf, por «canales» (xsettings, xfwm4, xfce4-panel...): un canal en
# /etc/xdg/xfce4/xfconf/xfce-perchannel-xml/ es el valor por defecto de todos.
#
#   1. El arte, original de Rhizome (el de Windows es de Microsoft y no se puede usar): fondo de escritorio e icono
#      del botón de Inicio, en SVG
#   2. GTK (xsettings): tema Fluent-round-Light, iconos Fluent-light, cursores blancos y la letra Selawik
#   3. Las ventanas (xfwm4): el tema Fluent, el título a la izquierda y minimizar, maximizar y cerrar a la derecha
#   4. El panel: uno solo, abajo, con el botón de Inicio y la barra de tareas en el centro, y la bandeja y el reloj
#      (la hora encima de la fecha) a la derecha
#   5. El menú Inicio (Whisker Menu) y la barra de tareas (Docklike)
#   6. El escritorio: sin los iconos de la carpeta personal ni del sistema de archivos, como Windows
#   7. Teclas: la tecla Windows sola abre el menú Inicio (Xfce ya trae Windows+E y Windows+R)
#   8. Los programas de prueba que instala el libro, fuera del menú
#   9. La pantalla de entrada (lightdm-gtk-greeter), con el mismo aspecto
#  10. Quien ya tenía su configuración de Xfce (las pruebas de la fase C): se aparta, para que salga la nueva
for p in /usr/share/themes/Fluent-round-Light /usr/share/icons/Fluent-light /usr/share/icons/Fluent-dark-cursors \
         /usr/share/fonts/selawik /usr/lib/xfce4/panel/plugins/libwhiskermenu.so \
         /usr/lib/xfce4/panel/plugins/libdocklike.so /etc/lightdm; do
    [ -e "$p" ] || { echo "Falta $p: este script va después de los paquetes de la fase D"; exit 1; }
done
X=/etc/xdg/xfce4/xfconf/xfce-perchannel-xml

echo "== 1. El arte de Rhizome"
# El fondo: claro, con tres capas de olas azules translúcidas y, entre ellas, un rizoma (nodos unidos por raíces).
# xfdesktop@3 lo lleva como fondo por defecto (reemplazos() de blfs-paquete.sh) y el greeter lo usa también.
# Solo degradados, sin filtros: librsvg lo dibuja en menos de una décima de segundo
install -v -d -m755 /usr/share/backgrounds/rhizome
cat > /usr/share/backgrounds/rhizome/rhizome.svg << "EOF"
<?xml version="1.0" encoding="UTF-8"?>
<!-- Rhizome OS · fondo de escritorio «tessera», claro. Original, hecho para Rhizome OS. -->
<svg xmlns="http://www.w3.org/2000/svg" width="1920" height="1080" viewBox="0 0 1920 1080" preserveAspectRatio="xMidYMid slice">
  <defs>
    <linearGradient id="cielo" x1="0" y1="0" x2="0.35" y2="1">
      <stop offset="0" stop-color="#f6f9fd"/>
      <stop offset="0.55" stop-color="#e3eefa"/>
      <stop offset="1" stop-color="#c9ddf4"/>
    </linearGradient>
    <radialGradient id="luz" cx="1180" cy="330" r="760" gradientUnits="userSpaceOnUse">
      <stop offset="0" stop-color="#ffffff" stop-opacity="0.95"/>
      <stop offset="0.45" stop-color="#ffffff" stop-opacity="0.45"/>
      <stop offset="1" stop-color="#ffffff" stop-opacity="0"/>
    </radialGradient>
    <linearGradient id="ola1" x1="0" y1="0" x2="1" y2="0.4">
      <stop offset="0" stop-color="#a9d2fb"/>
      <stop offset="0.6" stop-color="#7fb9f5"/>
      <stop offset="1" stop-color="#b9dcfd"/>
    </linearGradient>
    <linearGradient id="ola2" x1="0" y1="0.2" x2="1" y2="0">
      <stop offset="0" stop-color="#3f8ee9"/>
      <stop offset="0.5" stop-color="#2f7be3"/>
      <stop offset="1" stop-color="#5aa7f2"/>
    </linearGradient>
    <linearGradient id="ola3" x1="0" y1="0" x2="1" y2="0.3">
      <stop offset="0" stop-color="#0d4fbf"/>
      <stop offset="0.55" stop-color="#1663d4"/>
      <stop offset="1" stop-color="#0a43a8"/>
    </linearGradient>
    <linearGradient id="cinta" x1="0" y1="1" x2="1" y2="0">
      <stop offset="0" stop-color="#ffffff" stop-opacity="0"/>
      <stop offset="0.5" stop-color="#ffffff" stop-opacity="0.55"/>
      <stop offset="1" stop-color="#ffffff" stop-opacity="0"/>
    </linearGradient>
    <radialGradient id="halo">
      <stop offset="0" stop-color="#ffffff" stop-opacity="0.65"/>
      <stop offset="1" stop-color="#ffffff" stop-opacity="0"/>
    </radialGradient>
  </defs>

  <rect width="1920" height="1080" fill="url(#cielo)"/>
  <rect width="1920" height="1080" fill="url(#luz)"/>

  <!-- una cinta de luz que cruza el cielo -->
  <path d="M-60,700 C420,520 860,300 1980,180 L1980,250 C900,380 480,600 -60,780 Z" fill="url(#cinta)" opacity="0.7"/>

  <!-- tres capas de olas, de la más lejana a la más cercana -->
  <path d="M0,610 C330,540 640,560 930,615 C1230,672 1540,610 1920,540 L1920,1080 L0,1080 Z" fill="url(#ola1)" opacity="0.75"/>
  <path d="M0,610 C330,540 640,560 930,615 C1230,672 1540,610 1920,540" fill="none" stroke="#ffffff" stroke-opacity="0.7" stroke-width="2"/>

  <path d="M0,760 C300,690 650,700 970,758 C1280,815 1590,765 1920,700 L1920,1080 L0,1080 Z" fill="url(#ola2)" opacity="0.8"/>
  <path d="M0,760 C300,690 650,700 970,758 C1280,815 1590,765 1920,700" fill="none" stroke="#ffffff" stroke-opacity="0.55" stroke-width="2"/>

  <path d="M0,905 C360,845 710,862 1010,906 C1330,952 1650,905 1920,866 L1920,1080 L0,1080 Z" fill="url(#ola3)" opacity="0.92"/>
  <path d="M0,905 C360,845 710,862 1010,906 C1330,952 1650,905 1920,866" fill="none" stroke="#ffffff" stroke-opacity="0.4" stroke-width="2"/>

  <!-- el rizoma: una red de nodos que crece entre las olas -->
  <g fill="none" stroke="#ffffff" stroke-linecap="round" stroke-opacity="0.8" stroke-width="3">
    <path d="M560,700 Q650,640 760,652"/>
    <path d="M760,652 Q860,660 960,712"/>
    <path d="M960,712 Q1050,650 1150,662"/>
    <path d="M1150,662 Q1250,672 1345,712"/>
    <path d="M760,652 Q790,730 860,790"/>
    <path d="M960,712 Q1000,770 1062,806"/>
    <path d="M1150,662 Q1170,740 1250,794"/>
    <path d="M860,790 Q960,820 1062,806"/>
    <path d="M1062,806 Q1150,780 1250,794"/>
    <path d="M1345,712 Q1330,760 1250,794"/>
    <path d="M560,700 Q600,790 700,836"/>
    <path d="M700,836 Q780,830 860,790"/>
  </g>
  <g fill="url(#halo)">
    <circle cx="560" cy="700" r="22"/>
    <circle cx="760" cy="652" r="28"/>
    <circle cx="960" cy="712" r="34"/>
    <circle cx="1150" cy="662" r="28"/>
    <circle cx="1345" cy="712" r="22"/>
    <circle cx="860" cy="790" r="22"/>
    <circle cx="1062" cy="806" r="26"/>
    <circle cx="1250" cy="794" r="22"/>
    <circle cx="700" cy="836" r="18"/>
  </g>
  <g fill="#ffffff">
    <circle cx="560" cy="700" r="5"/>
    <circle cx="760" cy="652" r="7"/>
    <circle cx="960" cy="712" r="9"/>
    <circle cx="1150" cy="662" r="7"/>
    <circle cx="1345" cy="712" r="5"/>
    <circle cx="860" cy="790" r="5.5"/>
    <circle cx="1062" cy="806" r="7"/>
    <circle cx="1250" cy="794" r="5.5"/>
    <circle cx="700" cy="836" r="4.5"/>
  </g>
</svg>
EOF
# El botón de Inicio: un rizoma (un nodo y tres raíces), en el azul de Fluent. Va en el tema «hicolor», el que todos
# los temas de iconos heredan, con el nombre rhizome-inicio
cat > /usr/share/icons/hicolor/scalable/apps/rhizome-inicio.svg << "EOF"
<?xml version="1.0" encoding="UTF-8"?>
<!-- Rhizome OS · el botón de Inicio: un rizoma (un nodo y sus raíces). Original, hecho para Rhizome OS. -->
<svg xmlns="http://www.w3.org/2000/svg" width="48" height="48" viewBox="0 0 48 48">
  <defs>
    <!-- en coordenadas absolutas: con las relativas, la raíz del medio (una línea vertical, de ancho 0) no se pintaría -->
    <linearGradient id="azul" gradientUnits="userSpaceOnUse" x1="6" y1="4" x2="42" y2="44">
      <stop offset="0" stop-color="#3aa0f3"/>
      <stop offset="1" stop-color="#0058b8"/>
    </linearGradient>
  </defs>
  <g fill="none" stroke="url(#azul)" stroke-width="4.5" stroke-linecap="round">
    <path d="M22,18 C17,25 13,28 10,35"/>
    <path d="M24,20 L24,38"/>
    <path d="M26,18 C31,25 35,28 38,35"/>
  </g>
  <g fill="url(#azul)">
    <circle cx="24" cy="14" r="9"/>
    <circle cx="10" cy="37" r="5"/>
    <circle cx="24" cy="40" r="5"/>
    <circle cx="38" cy="37" r="5"/>
  </g>
  <circle cx="21" cy="11" r="3" fill="#ffffff" fill-opacity="0.45"/>
</svg>
EOF
chmod 644 /usr/share/backgrounds/rhizome/rhizome.svg /usr/share/icons/hicolor/scalable/apps/rhizome-inicio.svg
gtk-update-icon-cache -q -f -t /usr/share/icons/hicolor

echo "== 2. GTK: tema, iconos, cursores y letra (xsettings)"
# xsettings.xml lo instala xfce4-settings con Adwaita y «Sans 10»; aquí se cambian solo estos valores
pon() {   # pon <propiedad> <valor>: cambia el valor de una propiedad que ya está en xsettings.xml
    grep -q "<property name=\"$1\" " $X/xsettings.xml || { echo "  xsettings.xml no tiene «$1»"; exit 1; }
    sed -i "s|\(<property name=\"$1\" type=\"[a-z]*\" value=\"\)[^\"]*\"|\1$2\"|" $X/xsettings.xml
}
pon ThemeName       Fluent-round-Light     # el tema de las ventanas de los programas
pon IconThemeName   Fluent-light           # iconos; «-light»: los de la barra, en gris oscuro, para un panel claro
pon CursorThemeName Fluent-dark-cursors    # el puntero blanco con borde negro, como el de Windows (el «dark» es
                                           #   porque se hizo para temas oscuros)
pon CursorThemeSize 24
pon FontName        "Selawik 10"           # la sustituta libre de Segoe UI, la letra de Windows
pon Antialias       1                      # letras suavizadas...
pon HintStyle       hintslight             # ...y ajustadas un poco a los píxeles, como en Windows
# Lo mismo para los programas GTK que arrancan fuera de Xfce (sin quien les pase los xsettings), y el puntero por
# defecto de X (el que sale antes de entrar y en los programas que no son GTK)
install -v -d -m755 /etc/gtk-3.0 /usr/share/icons/default
cat > /etc/gtk-3.0/settings.ini << "EOF"
# Rhizome OS: el aspecto por defecto de GTK 3 fuera de Xfce (scripts/blfs/10-escritorio-w11.sh)
[Settings]
gtk-theme-name=Fluent-round-Light
gtk-icon-theme-name=Fluent-light
gtk-cursor-theme-name=Fluent-dark-cursors
gtk-cursor-theme-size=24
gtk-font-name=Selawik 10
EOF
cat > /usr/share/icons/default/index.theme << "EOF"
# Rhizome OS: el puntero por defecto de X (scripts/blfs/10-escritorio-w11.sh)
[Icon Theme]
Inherits=Fluent-dark-cursors
EOF

echo "== 3. Las ventanas (xfwm4)"
# O|HMC: a la izquierda el icono del programa (O, abre el menú de la ventana) y el título; a la derecha minimizar (H),
# maximizar (M) y cerrar (C). Un solo escritorio, como Windows de serie: el panel no lleva el selector de escritorios
cat > $X/xfwm4.xml << "EOF"
<?xml version="1.0" encoding="UTF-8"?>
<!-- Rhizome OS: el aspecto de las ventanas para todos los usuarios (scripts/blfs/10-escritorio-w11.sh) -->
<channel name="xfwm4" version="1.0">
  <property name="general" type="empty">
    <property name="theme" type="string" value="Fluent-round-Light"/>
    <property name="title_font" type="string" value="Selawik Semibold 9"/>
    <property name="title_alignment" type="string" value="left"/>
    <property name="button_layout" type="string" value="O|HMC"/>
    <property name="workspace_count" type="int" value="1"/>
  </property>
</channel>
EOF

echo "== 4. El panel"
# Un panel abajo (p=10), a todo el ancho (length 100) y de 48 px de alto, como la barra de Windows 11. De izquierda a
# derecha: un separador que se estira, el menú Inicio, la barra de tareas, otro separador que se estira (los dos
# separadores dejan el grupo del medio en el centro), la bandeja, el reloj y «mostrar el escritorio».
# Fondo (background-style 1, un color): el gris casi blanco de la barra de Windows 11 (#f3f3f3), opaco. Con un 10 % de
# transparencia, para que el fondo de escritorio tiñera la barra como en Windows, salía más gris (#dbdbdb: mezclado
# con negro, no con el fondo).
# Reloj (modo 2, digital): digital-layout 1 pone la hora encima de la fecha, como Windows.
# Bandeja: iconos de 16 px, simbólicos (de un color, como los de Windows 11) y en una sola fila.
#
# El centrado. El panel de Xfce no sabe centrar: reparte el hueco que sobra entre los dos separadores que se estiran
# a partes iguales (panel/panel-itembar.c, panel_itembar_size_allocate), así que el grupo del medio queda en el centro
# del HUECO, no de la pantalla: corrido a la izquierda la mitad de lo que mide el grupo de la derecha (unos 116 px,
# medidos en la pantalla). Para compensarlo, a la izquierda del todo van 15 separadores transparentes, que miden 8 px
# cada uno (plugins/separator/separator.c, SEPARATOR_SIZE): 120 px, lo mismo que el grupo de la derecha, con lo que
# el del medio queda centrado a cualquier resolución. No se ven ni se pueden pulsar. Con dos paneles superpuestos
# (lo que se suele hacer) no vale: xfwm4 sube el panel en el que se pulsa por encima del otro y lo taparía.
# Van con los números 101 a 115, para que los de verdad sigan siendo el 1 al 9
RELLENO=$(seq 101 115)
{
cat << "EOF"
<?xml version="1.0" encoding="UTF-8"?>
<!-- Rhizome OS: el panel por defecto de todos los usuarios, al estilo de Windows 11 (scripts/blfs/10-escritorio-w11.sh) -->
<channel name="xfce4-panel" version="1.0">
  <property name="configver" type="int" value="2"/>
  <property name="panels" type="array">
    <value type="int" value="1"/>
    <property name="dark-mode" type="bool" value="false"/>
    <property name="panel-1" type="empty">
      <property name="position" type="string" value="p=10;x=0;y=0"/>
      <property name="length" type="uint" value="100"/>
      <property name="position-locked" type="bool" value="true"/>
      <property name="size" type="uint" value="48"/>
      <property name="icon-size" type="uint" value="24"/>
      <property name="background-style" type="uint" value="1"/>
      <property name="background-rgba" type="array">
        <value type="double" value="0.952941"/>
        <value type="double" value="0.952941"/>
        <value type="double" value="0.952941"/>
        <value type="double" value="1.000000"/>
      </property>
      <property name="plugin-ids" type="array">
EOF
for i in $RELLENO 1 2 3 4 5 6 7 8 9; do
    echo "        <value type=\"int\" value=\"$i\"/>"
done
cat << "EOF"
      </property>
    </property>
  </property>
  <property name="plugins" type="empty">
EOF
for i in $RELLENO; do
    echo "    <property name=\"plugin-$i\" type=\"string\" value=\"separator\">"
    echo "      <property name=\"style\" type=\"uint\" value=\"0\"/>"
    echo "    </property>"
done
cat << "EOF"
    <property name="plugin-1" type="string" value="separator">
      <property name="expand" type="bool" value="true"/>
      <property name="style" type="uint" value="0"/>
    </property>
    <property name="plugin-2" type="string" value="whiskermenu"/>
    <property name="plugin-3" type="string" value="docklike"/>
    <property name="plugin-4" type="string" value="separator">
      <property name="expand" type="bool" value="true"/>
      <property name="style" type="uint" value="0"/>
    </property>
    <property name="plugin-5" type="string" value="systray">
      <property name="icon-size" type="int" value="16"/>
      <property name="square-icons" type="bool" value="false"/>
      <property name="symbolic-icons" type="bool" value="true"/>
      <property name="single-row" type="bool" value="true"/>
    </property>
    <property name="plugin-6" type="string" value="separator">
      <property name="style" type="uint" value="0"/>
    </property>
    <property name="plugin-7" type="string" value="clock">
      <property name="mode" type="uint" value="2"/>
      <property name="digital-layout" type="uint" value="1"/>
      <property name="digital-time-format" type="string" value="%H:%M"/>
      <property name="digital-date-format" type="string" value="%d/%m/%Y"/>
      <property name="digital-time-font" type="string" value="Selawik 9"/>
      <property name="digital-date-font" type="string" value="Selawik 9"/>
      <property name="tooltip-format" type="string" value="%A, %-e de %B de %Y"/>
    </property>
    <property name="plugin-8" type="string" value="separator">
      <property name="style" type="uint" value="0"/>
    </property>
    <property name="plugin-9" type="string" value="showdesktop"/>
  </property>
</channel>
EOF
} > $X/xfce4-panel.xml

echo "== 5. El menú Inicio (Whisker Menu) y la barra de tareas (Docklike)"
# Whisker lee sus valores por defecto de /etc/xdg/xfce4/whiskermenu/defaults.rc (lo dice su plugin.cpp). Como el
# Inicio de Windows 11: solo el icono en el botón, los anclados en cuadrícula (view-mode 0) con iconos de 32 px
# (launcher-icon-size 2), el buscador arriba y el usuario y los botones de apagar abajo. Fuera los botones que aquí no
# hacen nada: bloquear (no hay salvapantallas), cambiar de usuario, suspender e hibernar (en una máquina virtual)
install -v -d -m755 /etc/xdg/xfce4/whiskermenu
cat > /etc/xdg/xfce4/whiskermenu/defaults.rc << "EOF"
# Rhizome OS: el menú Inicio por defecto (scripts/blfs/10-escritorio-w11.sh)
favorites=thunar.desktop,xfce4-terminal.desktop,org.xfce.mousepad.desktop,xfce-settings-manager.desktop
button-icon=rhizome-inicio
button-title=Inicio
show-button-title=false
show-button-icon=true
view-mode=0
launcher-icon-size=2
launcher-show-description=false
category-icon-size=1
menu-width=560
menu-height=600
recent-items-max=8
position-search-alternate=true
position-commands-alternate=true
position-profile-alternate=true
show-command-lockscreen=false
show-command-switchuser=false
show-command-suspend=false
show-command-hibernate=false
show-command-menueditor=false
show-command-profile=false
EOF
# Docklike, si el usuario no tiene la suya, lee /etc/xdg/xfce4/panel/docklike.rc (lo dice su Settings.cpp). Los
# anclados van por su id de aplicación (el nombre del .desktop sin «.desktop»). Los programas abiertos llevan debajo
# una rayita corta y centrada (estilo 2, «rects»: con una ventana, un trazo de 1/4,5 del ancho del botón; Group.cpp),
# como Windows 11: azul en el programa activo (#005fb8, el azul de Windows 11 en claro) y gris en los demás. Iconos
# de 24 px, los mismos que el botón de Inicio (el icon-size del panel); sin forceIconSize, Docklike los hace de 32
cat > /etc/xdg/xfce4/panel/docklike.rc << "EOF"
# Rhizome OS: la barra de tareas por defecto (scripts/blfs/10-escritorio-w11.sh)
[user]
pinned=thunar;xfce4-terminal;org.xfce.mousepad;
forceIconSize=true
iconSize=24
indicatorStyle=2
inactiveIndicatorStyle=2
indicatorOrientation=0
indicatorColorFromTheme=false
indicatorColor=rgb(0,95,184)
inactiveColor=rgb(138,138,138)
noWindowsListIfSingle=true
EOF

echo "== 6. El escritorio"
# El fondo no va aquí: es el que lleva xfdesktop dentro (xfdesktop@3). Iconos: Windows 11 solo enseña la papelera
cat > $X/xfce4-desktop.xml << "EOF"
<?xml version="1.0" encoding="UTF-8"?>
<!-- Rhizome OS: el escritorio por defecto (scripts/blfs/10-escritorio-w11.sh) -->
<channel name="xfce4-desktop" version="1.0">
  <property name="desktop-icons" type="empty">
    <property name="file-icons" type="empty">
      <property name="show-home" type="bool" value="false"/>
      <property name="show-filesystem" type="bool" value="false"/>
      <property name="show-trash" type="bool" value="true"/>
      <property name="show-removable" type="bool" value="true"/>
    </property>
  </property>
</channel>
EOF

echo "== 7. Teclas"
# La tecla Windows sola abre el menú Inicio (Xubuntu lo trae igual), y Alt+F1, que abría el menú de aplicaciones
# clásico de Xfce (que ya no está en el panel), también. Windows+E (Thunar) y Windows+R (Ejecutar) ya venían
K=$X/xfce4-keyboard-shortcuts.xml
sed -i 's|\(<property name="&lt;Alt&gt;F1" type="string" value="\)[^"]*"|\1xfce4-popup-whiskermenu"|' $K
grep -q '<property name="Super_L" ' $K ||
    sed -i '/<property name="&lt;Alt&gt;F1" /a\      <property name="Super_L" type="string" value="xfce4-popup-whiskermenu"/>' $K

echo "== 8. Los programas de prueba, fuera del menú"
# Los instala el libro como parte de GTK y de VTE: demostraciones para programadores y «Vte App», un terminal de prueba.
# Siguen instalados (se pueden lanzar desde un terminal); solo dejan de salir en el menú (NoDisplay=true). UXTerm es
# XTerm con UTF-8, que XTerm ya usa aquí. Si se reconstruye uno de estos paquetes, hay que volver a pasar este script
for d in org.gnome.Vte.App.Gtk3 gtk3-demo gtk3-widget-factory gtk3-icon-browser uxterm; do
    f=/usr/share/applications/$d.desktop
    [ -e "$f" ] || continue
    if grep -q '^NoDisplay=' "$f"; then sed -i 's/^NoDisplay=.*/NoDisplay=true/' "$f"
    else sed -i '0,/^\[Desktop Entry\]$/s//[Desktop Entry]\nNoDisplay=true/' "$f"; fi
    echo "  $d: oculto"
done
if command -v update-desktop-database > /dev/null; then update-desktop-database -q /usr/share/applications; fi

echo "== 9. La pantalla de entrada"
# Sale al cerrar la sesión (al arrancar se entra solo: 11-entrada-automatica.sh). Mismo tema, letra y fondo que el
# escritorio. Arriba: el nombre de la máquina, el reloj, la distribución del teclado, accesibilidad y apagar.
# Las fechas (aquí y en el reloj del panel) las escribe g_date_time_format, de GLib: «%-e», el día sin relleno; con
# «%e», los días de una cifra llevan delante un espacio («domingo,  6 de diciembre»)
cat > /etc/lightdm/lightdm-gtk-greeter.conf << "EOF"
# Rhizome OS: el aspecto de la pantalla de entrada (scripts/blfs/10-escritorio-w11.sh)
[greeter]
background=/usr/share/backgrounds/rhizome/rhizome.svg
user-background=false
theme-name=Fluent-round-Light
icon-theme-name=Fluent-light
cursor-theme-name=Fluent-dark-cursors
cursor-theme-size=24
font-name=Selawik 11
xft-antialias=true
xft-hintstyle=hintslight
xft-rgba=none
indicators=~host;~spacer;~clock;~spacer;~layout;~a11y;~power
clock-format=%H:%M · %A, %-e de %B
EOF

echo "== 10. Quien ya tenía configuración de Xfce"
# Lo de cada usuario manda sobre los valores por defecto: con la configuración de las pruebas de la fase C (el panel de
# arriba, Adwaita), no se vería nada de lo nuevo. Se aparta con la fecha, no se borra
fecha=$(date +%Y%m%d-%H%M)
for casa in /root /home/*; do
    [ -d "$casa/.config/xfce4" ] || continue
    mv "$casa/.config/xfce4" "$casa/.config/xfce4.antes-de-rhizome-$fecha"
    echo "  $casa/.config/xfce4 -> xfce4.antes-de-rhizome-$fecha"
done

echo "== Comprobación"
for f in $X/xsettings.xml $X/xfwm4.xml $X/xfce4-panel.xml $X/xfce4-desktop.xml $X/xfce4-keyboard-shortcuts.xml \
         /usr/share/backgrounds/rhizome/rhizome.svg /usr/share/icons/hicolor/scalable/apps/rhizome-inicio.svg; do
    xmllint --noout "$f" && echo "  $f: XML correcto"
done
grep -E 'name="(ThemeName|IconThemeName|CursorThemeName|FontName)"' $X/xsettings.xml | sed 's/^ */  /'
grep -E '"Super_L"|"&lt;Alt&gt;F1"' $K | sed 's/^ */  /'
echo "  panel: $(grep -c 'value="separator"' $X/xfce4-panel.xml) separadores (15 de relleno y 4 de los de siempre)"
# rsvg-convert no escribe en /dev/null («no es un fichero normal»): a un fichero temporal, que luego se borra
t=$(mktemp --suffix=.png)
rsvg-convert -w 192 -h 108 /usr/share/backgrounds/rhizome/rhizome.svg -o "$t" && echo "  el fondo se dibuja bien"
rm -f "$t"
grep -a -q rhizome-inicio /usr/share/icons/hicolor/icon-theme.cache || { echo "  el icono de Inicio NO está en la caché de hicolor"; exit 1; }
echo "  el icono de Inicio está en la caché de hicolor"
