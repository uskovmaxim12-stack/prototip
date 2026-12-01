// =====================================================================
// Корпус датчика присутствия (макет): Arduino UNO + радар LD2420 + 3 светодиода
// Все размеры в миллиметрах. Принтер: Ender 3 (стол 220 x 220).
//
// КАК ПОЛЬЗОВАТЬСЯ:
//   1. Откройте файл в OpenSCAD (бесплатная программа, openscad.org).
//   2. Выберите деталь в переменной part ниже, нажмите F5 (просмотр),
//      затем F6 (расчёт) и "Экспорт в STL".
//   3. Сначала напечатайте "test" и подберите led_hole_d.
//
//   part = "test"  - тестовая планка для светодиодов (печатать первой)
//   part = "base"  - основание с передней панелью
//   part = "lid"   - съёмная крышка
//   part = "all"   - всё вместе на одном столе (для просмотра)
// =====================================================================

part = "all";   // "all", "base", "lid" или "test"

$fn = 48;

// ---------------- Светодиоды (главное для посадки) ----------------
led_hole_d   = 5.2;   // отверстие под светодиод 5 мм. Подбирается тестовой планкой
cb_d         = 6.3;   // выемка под ободок светодиода (изнутри)
cb_depth     = 1.0;   // глубина выемки
led_pitch    = 10;    // расстояние между светодиодами
led_from_right = 16;  // от правого края передней панели до столбика светодиодов
led_zc       = 16;    // высота центра среднего светодиода от низа корпуса

// ---------------- Плата Arduino UNO ----------------
board_w = 68.6;
board_d = 53.4;
// крепёжные отверстия UNO R3 (от левого нижнего угла платы)
holes = [[14.0, 2.5], [15.3, 50.7], [66.1, 7.6], [66.1, 35.5]];
pad        = 3.0;   // зазор между платой и стенкой
standoff_d = 7;     // диаметр стойки
standoff_h = 5;     // высота стойки
pin_d      = 3.0;   // штырёк, входит в отверстие платы (отверстие 3.2 мм)
pin_h      = 2.4;

// ---------------- Корпус ----------------
wall     = 2.4;     // толщина стенок
floor_t  = 2.4;     // толщина дна
total_h  = 34;      // общая высота вместе с крышкой
lid_t    = 2.4;     // толщина крышки
corner_r = 4;       // скругление вертикальных рёбер
lid_clr  = 0.25;    // зазор крышки (если крышка болтается, уменьшите; тугая - увеличьте)
lip_h    = 3.5;     // высота бортика крышки
lip_t    = 1.6;     // толщина бортика крышки

// ---------------- Окно радара (макет, размеры примерные) ----------------
win_w = 26;
win_h = 26;
win_x = 6;          // от левого края
win_z = 4;          // от низа
skin  = 1.2;        // тонкая стенка перед радаром

// ---------------- Вырезы под разъёмы (левая стенка) ----------------
cut_power_jack = true;   // false - не делать вырез под круглое гнездо питания
usb_y  = 31;  usb_w  = 14;   // положение и ширина выреза под USB (от края платы)
jack_y = 3;   jack_w = 13;   // то же для гнезда питания
conn_h = 12.5;               // высота выреза

// ---------------- Расчёт (не трогать) ----------------
W = board_w + 2*pad + 2*wall;
D = board_d + 2*pad + 2*wall;
base_h  = total_h - lid_t;
board_x0 = wall + pad;
board_y0 = wall + pad;
board_z  = floor_t + standoff_h;
conn_z   = board_z + 1.2;
led_x    = W - led_from_right;
Rin      = max(corner_r - wall, 0.3);

// Скруглённая коробка
module rrect(w, d, h, r) {
    linear_extrude(height = h)
        hull()
            for (x = [r, w - r])
                for (y = [r, d - r])
                    translate([x, y]) circle(r = r);
}

module base() {
    difference() {
        union() {
            // стенки и дно
            difference() {
                rrect(W, D, base_h, corner_r);
                translate([wall, wall, floor_t])
                    rrect(W - 2*wall, D - 2*wall, base_h, Rin);
            }
            // стойки со штырьками под отверстия платы
            for (h = holes)
                translate([board_x0 + h[0], board_y0 + h[1], floor_t - 0.01]) {
                    cylinder(d = standoff_d, h = standoff_h + 0.01);
                    translate([0, 0, standoff_h]) cylinder(d = pin_d, h = pin_h);
                }
        }

        // три отверстия под светодиоды с выемкой под ободок
        for (i = [-1 : 1])
            translate([led_x, 0, led_zc + i*led_pitch]) {
                translate([0, -0.1, 0]) rotate([-90, 0, 0])
                    cylinder(d = led_hole_d, h = wall + 0.2);
                translate([0, wall - cb_depth, 0]) rotate([-90, 0, 0])
                    cylinder(d = cb_d, h = cb_depth + 0.1);
            }

        // окно радара: углубление изнутри, снаружи остаётся тонкая стенка
        translate([win_x, skin, win_z])
            cube([win_w, wall - skin + 0.01, win_h]);

        // вырез под USB
        translate([-0.1, board_y0 + usb_y, conn_z])
            cube([wall + 0.2, usb_w, conn_h]);

        // вырез под гнездо питания
        if (cut_power_jack)
            translate([-0.1, board_y0 + jack_y, conn_z])
                cube([wall + 0.2, jack_w, conn_h]);
    }
}

module lid() {
    lw = W - 2*wall - 2*lid_clr;
    ld = D - 2*wall - 2*lid_clr;
    lr = max(Rin - lid_clr, 0.4);
    rrect(W, D, lid_t, corner_r);
    translate([wall + lid_clr, wall + lid_clr, lid_t - 0.01])
        difference() {
            rrect(lw, ld, lip_h + 0.01, lr);
            translate([lip_t, lip_t, -0.1])
                rrect(lw - 2*lip_t, ld - 2*lip_t, lip_h + 0.3, max(lr - lip_t, 0.3));
        }
}

// Тестовая планка: 5 отверстий 5.0 ... 5.4 мм слева направо.
// Печатать стоя, как в модели (отверстия горизонтальные, как в корпусе).
module test_strip() {
    difference() {
        union() {
            cube([50, wall, 14]);
            cube([50, 10, 1.2]);
        }
        for (i = [0 : 4])
            translate([5 + i*10, -0.1, 8]) rotate([-90, 0, 0])
                cylinder(d = 5.0 + 0.1*i, h = wall + 0.2);
    }
}

if (part == "base") base();
else if (part == "lid") lid();
else if (part == "test") test_strip();
else {
    base();
    translate([W + 10, 0, 0]) lid();
    translate([0, D + 10, 0]) test_strip();
}
