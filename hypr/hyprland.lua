-- Configuración de Hyprland en Lua.

------------------
---- MONITORS ----
------------------

-- Pantalla integrada y monitor externo; el monitor HDMI queda a la izquierda.
hl.monitor({
    output = "eDP-1",
    mode = "highres@60",
    position = "0x0",
    scale = 1,
})

hl.monitor({
    output = "HDMI-A-1",
    mode = "highres",
    position = "-1920x0",
    scale = 1,
})

---------------------
---- MY PROGRAMS ----
---------------------

-- Aplicaciones usadas por los atajos de teclado.
local terminal = "ghostty"
local fileManager = "nautilus"
local menu = "rofi -show drun -show-icons -b"
local menuRun = "rofi -show run -show-icons -b"
local emoji = "rofi -show emoji"
local screenshot = "hyprshot -m region --output-folder /home/alday/Pictures/Screenshots/"

-------------------
---- AUTOSTART ----
-------------------

-- Inicia servicios del escritorio y aplica el tema oscuro al iniciar Hyprland.
hl.on("hyprland.start", function()
    hl.exec_cmd("hyprpaper")
    hl.exec_cmd("swaync")
    hl.exec_cmd("swayosd-server")
    hl.exec_cmd("hyprsunset")
    hl.exec_cmd("waybar")
    hl.exec_cmd("hypridle")
    hl.exec_cmd("udiskie --tray --automount --notify")
    hl.exec_cmd('gsettings set org.gnome.desktop.interface color-scheme "prefer-dark"')
    hl.exec_cmd('gsettings set org.gnome.desktop.interface gtk-theme "Adwaita"')
end)

-------------------------------
---- ENVIRONMENT VARIABLES ----
-------------------------------

-- Tamaño de cursores, integración con portales y plataformas gráficas.
hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")
hl.env("GTK_USE_PORTAL", "1")
hl.env("QT_QPA_PLATFORM", "wayland")
hl.env("XDG_CURRENT_DESKTOP", "Hyprland")
hl.env("QT_QPA_PLATFORMTHEME", "qt6ct")

-----------------------
---- LOOK AND FEEL ----
-----------------------

-- Espaciado, bordes, distribución, sombras, desenfoque y entrada.
hl.config({
    general = {
        gaps_in = 3,
        gaps_out = 5,
        border_size = 0,
        col = {
            active_border = "rgb(1b61e3)",
            inactive_border = "rgb(0a49a1)",
        },
        resize_on_border = false,
        allow_tearing = false,
        layout = "dwindle",
    },

    decoration = {
        rounding = 10,
        rounding_power = 2,
        active_opacity = 1,
        inactive_opacity = 1,
        dim_inactive = true,
        dim_strength = 0.2,
        shadow = {
            enabled = true,
            range = 10,
            render_power = 3,
            color = "rgba(1a1a1aee)",
        },
        blur = {
            enabled = true,
            size = 10,
            passes = 2,
            vibrancy = 0.1696,
        },
    },

    animations = {
        enabled = true,
    },

    dwindle = {
        preserve_split = true,
    },

    master = {
        new_status = "master",
    },

    misc = {
        force_default_wallpaper = 0,
        disable_hyprland_logo = true,
        disable_splash_rendering = true,
    },

    input = {
        kb_layout = "us",
        kb_variant = "",
        kb_model = "",
        kb_options = "",
        kb_rules = "",
        follow_mouse = 1,
        sensitivity = 0,
        touchpad = {
            natural_scroll = true,
        },
    },
})

-- Curvas que controlan la aceleración de las animaciones.
hl.curve("easeOutQuint", { type = "bezier", points = { {0.23, 1}, {0.32, 1} } })
hl.curve("easeInOutCubic", { type = "bezier", points = { {0.65, 0.05}, {0.36, 1} } })
hl.curve("linear", { type = "bezier", points = { {0, 0}, {1, 1} } })
hl.curve("almostLinear", { type = "bezier", points = { {0.5, 0.5}, {0.75, 1.0} } })
hl.curve("quick", { type = "bezier", points = { {0.15, 0}, {0.1, 1} } })

-- Animaciones de ventanas, capas, bordes y cambios de espacio de trabajo.
hl.animation({ leaf = "global", enabled = true, speed = 10, bezier = "default" })
hl.animation({ leaf = "border", enabled = true, speed = 5.39, bezier = "easeOutQuint" })
hl.animation({ leaf = "windows", enabled = true, speed = 4.79, bezier = "easeOutQuint" })
hl.animation({ leaf = "windowsIn", enabled = true, speed = 4.1, bezier = "easeOutQuint", style = "popin 10%" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 1.49, bezier = "linear", style = "popin 10%" })
hl.animation({ leaf = "fadeIn", enabled = true, speed = 1.73, bezier = "almostLinear" })
hl.animation({ leaf = "fadeOut", enabled = true, speed = 1.46, bezier = "almostLinear" })
hl.animation({ leaf = "fade", enabled = true, speed = 3.03, bezier = "quick" })
hl.animation({ leaf = "layers", enabled = true, speed = 3.81, bezier = "easeOutQuint" })
hl.animation({ leaf = "layersIn", enabled = true, speed = 4, bezier = "easeOutQuint", style = "fade" })
hl.animation({ leaf = "layersOut", enabled = true, speed = 1.5, bezier = "linear", style = "fade" })
hl.animation({ leaf = "fadeLayersIn", enabled = true, speed = 1.79, bezier = "almostLinear" })
hl.animation({ leaf = "fadeLayersOut", enabled = true, speed = 1.39, bezier = "almostLinear" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 1.94, bezier = "almostLinear", style = "slide" })
hl.animation({ leaf = "workspacesIn", enabled = true, speed = 4, bezier = "easeOutQuint", style = "slide" })
hl.animation({ leaf = "workspacesOut", enabled = true, speed = 4, bezier = "easeOutQuint", style = "slide" })

----------------
---- LAYERS ----
----------------

-- Aplica desenfoque a Waybar.
hl.layer_rule({
    name = "waybar_blur",
    match = { namespace = "^(waybar)$" },
    blur = true,
    ignore_alpha = 0,
})

-- Aplica desenfoque y animación de entrada a Rofi.
hl.layer_rule({
    name = "rofi_animation",
    match = { namespace = "^(rofi)$" },
    blur = true,
    ignore_alpha = 0,
    animation = "popin 20%",
})

---------------
---- INPUT ----
---------------

-- Cambia de espacio de trabajo al deslizar tres dedos horizontalmente.
hl.gesture({
    fingers = 3,
    direction = "horizontal",
    action = "workspace",
})

-- Sensibilidad y comportamiento del ratón epic-mouse-v1.
hl.device({
    name = "epic-mouse-v1",
    sensitivity = -0.5,
    disable_while_typing = false,
})

---------------------
---- KEYBINDINGS ----
---------------------

local mainMod = "SUPER"
local superHeld = false
local superUsed = false

-- Atajos para bloquear, abrir aplicaciones y controlar ventanas.
hl.bind(mainMod .. " + Escape", hl.dsp.exec_cmd("hyprlock"))
hl.bind(mainMod .. " + F1", hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + N", hl.dsp.exec_cmd(emoji))
hl.bind(mainMod .. " + F2", hl.dsp.exec_cmd(fileManager))
hl.bind(mainMod .. " + Space", hl.dsp.exec_cmd(menuRun))
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.exec_cmd(screenshot))
hl.bind(mainMod .. " + X", hl.dsp.window.close())
hl.bind(mainMod .. " + M", hl.dsp.exit())
hl.bind(mainMod .. " + V", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mainMod .. " + P", hl.dsp.window.pseudo())
hl.bind(mainMod .. " + J", hl.dsp.layout("togglesplit"))

-- Abre Rofi al soltar Super solo; si se usó otro atajo, no abre el menú.
hl.bind(mainMod .. " + SUPER_L", function()
    superHeld = true
    superUsed = false
end)

hl.bind(mainMod .. " + SUPER_L", function()
    local openMenu = superHeld and not superUsed
    superHeld = false
    if openMenu then
        return hl.dispatch(hl.dsp.exec_cmd("pkill rofi || " .. menu))
    end
end, { release = true })

-- Marca como atajo cualquier tecla distinta de Super mientras Super está pulsada.
hl.on("input.keyboard.key", function(keycode, _, state)
    if state == 1 and superHeld and keycode ~= 133 and keycode ~= 134 then
        superUsed = true
    end
end)

-- Bloquea la sesión al cerrar la tapa del portátil.
hl.bind("switch:off:Lid Switch", hl.dsp.exec_cmd("hyprlock --grace 0"), { locked = true })

-- Mueve el foco entre ventanas con Super y las teclas WASD.
hl.bind(mainMod .. " + A", hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + D", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + W", hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + S", hl.dsp.focus({ direction = "down" }))

hl.bind(mainMod .. " + E", hl.dsp.focus({ workspace = "+1" }))
hl.bind(mainMod .. " + Q", hl.dsp.focus({ workspace = "-1" }))

-- Mueve la ventana activa al espacio anterior o siguiente.
hl.bind(mainMod .. " + SHIFT + Q", hl.dsp.window.move({ workspace = "-1" }))
hl.bind(mainMod .. " + SHIFT + E", hl.dsp.window.move({ workspace = "+1" }))

-- Cambia de espacio con Super + número y mueve ventanas con Super + Shift + número.
for i = 1, 10 do
    local key = i % 10
    hl.bind(mainMod .. " + " .. key, hl.dsp.focus({ workspace = i }))
    hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end

-- Recorre espacios con la rueda del ratón y mueve o redimensiona ventanas arrastrando.
hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + mouse_up", hl.dsp.focus({ workspace = "e-1" }))

hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Teclas multimedia para volumen, micrófono y brillo de pantalla.
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("swayosd-client --output-volume raise"), { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("swayosd-client --output-volume lower"), { locked = true, repeating = true })
hl.bind("XF86AudioMute", hl.dsp.exec_cmd("swayosd-client --output-volume mute-toggle"), { locked = true, repeating = true })
hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"), { locked = true, repeating = true })
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("swayosd-client --brightness raise"), { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("swayosd-client --brightness lower"), { locked = true, repeating = true })

-- Controles de reproducción multimedia.
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"), { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"), { locked = true })

--------------------------------
---- WINDOWS AND WORKSPACES ----
--------------------------------

-- Evita que las aplicaciones cambien su estado al solicitar maximizar.
hl.window_rule({
    name = "every",
    match = { class = ".*" },
    suppress_event = "maximize",
})

-- Centra la ventana flotante de btop con un tamaño fijo.
hl.window_rule({
    name = "btop",
    match = { class = "^(btop_floating)$" },
    float = true,
    size = "820 580",
    center = true,
})

-- Coloca los administradores de Bluetooth y audio como ventanas flotantes.
hl.window_rule({
    name = "bluetooth",
    match = { class = "blueman-manager" },
    float = true,
    size = "300 500",
    move = "1500 50",
    stay_focused = true,
})

hl.window_rule({
    name = "pavucontrol",
    match = { class = "org.pulseaudio.pavucontrol" },
    float = true,
    size = "300 500",
    move = "1500 50",
    stay_focused = true,
})
